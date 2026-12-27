import { errorMessage, json, preflight } from "../_shared/cors.ts";
import { chapaInitialize, chapaSimulation } from "../_shared/chapa.ts";
import { serviceClient } from "../_shared/supabase.ts";

function one(value: unknown): any {
  return Array.isArray(value) ? value[0] : value;
}

Deno.serve(async (req) => {
  const options = preflight(req);
  if (options) return options;
  if (req.method !== "POST") return json({ error: "METHOD_NOT_ALLOWED" }, 405);

  const service = serviceClient();
  let paymentId: string | null = null;
  try {
    const body = await req.json().catch(() => ({}));
    const penaltyId = typeof body.penalty_id === "string" ? body.penalty_id : "";
    const reference = typeof body.reference_number === "string"
      ? body.reference_number.trim().toUpperCase()
      : "";

    if (!penaltyId && !reference) return json({ error: "PENALTY_REQUIRED" }, 400);

    let query = service
      .from("penalties")
      .select(
        "id, reference_number, amount, status, drivers(full_name, phone, preferred_language)",
      );
    query = penaltyId ? query.eq("id", penaltyId) : query.eq("reference_number", reference);
    const { data: penaltyData, error: penaltyError } = await query.maybeSingle();
    if (penaltyError || !penaltyData) return json({ error: "PENALTY_NOT_FOUND" }, 404);
    const penalty = penaltyData as any;

    if (penalty.status !== "ISSUED") return json({ error: "PENALTY_NOT_PAYABLE", status: penalty.status }, 409);

    const driver = one(penalty.drivers);
    if (!driver) return json({ error: "DRIVER_NOT_FOUND" }, 422);

    const random = crypto.randomUUID().replace(/-/g, "").slice(0, 8).toUpperCase();
    const txRef = `EFP-${penalty.reference_number.replace(/[^A-Z0-9]/g, "")}-${Date.now().toString(36).toUpperCase()}${random}`;
    const simulated = chapaSimulation();

    const { data: payment, error: paymentError } = await service
      .from("payments")
      .insert({
        penalty_id: penalty.id,
        amount: penalty.amount,
        method: "CHAPA",
        transaction_ref: txRef,
        status: "PENDING",
        provider_response: simulated ? { simulated: true } : null,
      })
      .select("id")
      .single();
    if (paymentError || !payment) {
      return json({ error: "PAYMENT_CREATE_FAILED", detail: paymentError?.message }, 500);
    }
    paymentId = payment.id;

    if (simulated) {
      return json({
        simulated: true,
        tx_ref: txRef,
        amount: Number(penalty.amount),
        penalty_id: penalty.id,
        reference_number: penalty.reference_number,
      });
    }

    const nameParts = String(driver.full_name ?? "").trim().split(/\s+/);
    const firstName = nameParts[0] ?? "Driver";
    const lastName = nameParts.slice(1).join(" ") || firstName;
    const phone = String(driver.phone ?? "").replace(/^\+251/, "0");
    const callbackUrl = typeof body.callback_url === "string" && body.callback_url
      ? body.callback_url
      : (Deno.env.get("CHAPA_CALLBACK_URL") ??
        `${Deno.env.get("SUPABASE_URL")}/functions/v1/verify-chapa-payment`);
    const returnUrl = typeof body.return_url === "string" && body.return_url
      ? body.return_url
      : (Deno.env.get("CHAPA_RETURN_URL") || undefined);

    try {
      const init = await chapaInitialize({
        amount: Number(penalty.amount),
        tx_ref: txRef,
        callback_url: callbackUrl,
        return_url: returnUrl,
        first_name: firstName,
        last_name: lastName,
        phone_number: /^0[79]\d{8}$/.test(phone) ? phone : undefined,
        title: "EFP Traffic Penalty",
        description: `Penalty ${penalty.reference_number}`,
      });
      await service
        .from("payments")
        .update({ provider_response: { simulated: false, initialize: init.raw } })
        .eq("id", payment.id);
      return json({
        simulated: false,
        tx_ref: txRef,
        amount: Number(penalty.amount),
        penalty_id: penalty.id,
        reference_number: penalty.reference_number,
        checkout_url: init.checkout_url,
      });
    } catch (error) {
      await service
        .from("payments")
        .update({ status: "FAILED", provider_response: { error: errorMessage(error) } })
        .eq("id", payment.id);
      return json({ error: "CHAPA_INIT_FAILED", detail: errorMessage(error) }, 502);
    }
  } catch (error) {
    console.error(error);
    return json({ error: "CHAPA_INIT_FAILED", detail: errorMessage(error), payment_id: paymentId }, 500);
  }
});
