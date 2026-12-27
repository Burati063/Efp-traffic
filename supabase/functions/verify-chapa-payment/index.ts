import { errorMessage, json, preflight } from "../_shared/cors.ts";
import { chapaVerify } from "../_shared/chapa.ts";
import { serviceClient } from "../_shared/supabase.ts";

async function verifyPayment(txRef: string): Promise<Response> {
  if (!txRef) return json({ error: "TX_REF_REQUIRED" }, 400);
  const service = serviceClient();

  const { data: paymentData, error: paymentError } = await service
    .from("payments")
    .select("id, penalty_id, amount, status, method, provider_response")
    .eq("transaction_ref", txRef)
    .maybeSingle();
  if (paymentError || !paymentData) return json({ error: "PAYMENT_NOT_FOUND", paid: false }, 404);
  const payment = paymentData as any;

  if (payment.status === "SUCCESS") {
    const { data: penalty } = await service
      .from("penalties")
      .select("id, reference_number, status, payment_method, amount")
      .eq("id", payment.penalty_id)
      .single();
    return json({
      paid: true,
      status: "success",
      tx_ref: txRef,
      simulated: payment.provider_response?.simulated === true,
      penalty,
    });
  }

  const { data: penaltyData, error: penaltyError } = await service
    .from("penalties")
    .select("id, reference_number, status, amount, payment_method")
    .eq("id", payment.penalty_id)
    .single();
  if (penaltyError || !penaltyData) return json({ error: "PENALTY_NOT_FOUND", paid: false }, 404);
  const penalty = penaltyData as any;
  if (penalty.status !== "ISSUED") {
    return json({ error: "PENALTY_NOT_PAYABLE", paid: false, status: penalty.status }, 409);
  }

  const simulated = payment.provider_response?.simulated === true;
  let verified = false;
  let providerStatus = "pending";
  let providerData: Record<string, unknown> | null = null;
  let raw: unknown = null;

  if (simulated) {
    verified = true;
    providerStatus = "success";
    providerData = { simulated: true, amount: payment.amount, currency: "ETB", tx_ref: txRef };
    raw = { simulated: true };
  } else {
    try {
      const result = await chapaVerify(txRef);
      verified = result.verified;
      providerStatus = result.status;
      providerData = result.data;
      raw = result.raw;
    } catch (error) {
      return json({ error: "CHAPA_VERIFY_FAILED", detail: errorMessage(error), paid: false }, 502);
    }

    // Never trust a redirect or client claim: verify reference, currency and
    // amount against our own pending payment before settling.
    if (verified) {
      const returnedRef = String(providerData?.tx_ref ?? "");
      const returnedCurrency = String(providerData?.currency ?? "ETB").toUpperCase();
      const returnedAmount = Number(providerData?.amount);
      if (
        returnedRef !== txRef ||
        returnedCurrency !== "ETB" ||
        !Number.isFinite(returnedAmount) ||
        Math.abs(returnedAmount - Number(payment.amount)) > 0.009
      ) {
        await service
          .from("payments")
          .update({ provider_response: { simulated: false, verify: raw } })
          .eq("id", payment.id);
        return json(
          {
            error: "PAYMENT_MISMATCH",
            paid: false,
            detail: "Verified transaction does not match the pending payment",
          },
          422,
        );
      }
    }
  }

  if (!verified) {
    const nextStatus = providerStatus === "failed" ? "FAILED" : "PENDING";
    await service
      .from("payments")
      .update({
        status: nextStatus,
        provider_response: { simulated, verify: raw, verified_at: new Date().toISOString() },
      })
      .eq("id", payment.id);
    return json({ paid: false, status: providerStatus, tx_ref: txRef });
  }

  const { data: settled, error: settleError } = await service.rpc("record_chapa_payment", {
    p_tx_ref: txRef,
    p_provider_response: { ...providerData, simulated, verified_at: new Date().toISOString() },
  });
  if (settleError) {
    const notPayable = /PENALTY_NOT_PAYABLE|PAYMENT_NOT_FOUND|PAYMENT_AMOUNT_MISMATCH/.test(settleError.message);
    return json(
      { error: notPayable ? "PENALTY_NOT_PAYABLE" : "PAYMENT_SETTLE_FAILED", paid: false, detail: settleError.message },
      notPayable ? 409 : 500,
    );
  }

  return json({
    paid: true,
    status: "success",
    tx_ref: txRef,
    simulated,
    settled,
  });
}

Deno.serve(async (req) => {
  const options = preflight(req);
  if (options) return options;
  try {
    if (req.method === "GET") {
      // Chapa callback sends trx_ref; our own clients send tx_ref.
      const url = new URL(req.url);
      const txRef = url.searchParams.get("tx_ref") ?? url.searchParams.get("trx_ref") ?? "";
      return await verifyPayment(txRef);
    }
    if (req.method === "POST") {
      const body = await req.json().catch(() => ({}));
      const txRef = typeof body.tx_ref === "string"
        ? body.tx_ref
        : typeof body.trx_ref === "string"
          ? body.trx_ref
          : "";
      return await verifyPayment(txRef);
    }
    return json({ error: "METHOD_NOT_ALLOWED" }, 405);
  } catch (error) {
    console.error(error);
    return json({ error: "CHAPA_VERIFY_FAILED", detail: errorMessage(error), paid: false }, 500);
  }
});
