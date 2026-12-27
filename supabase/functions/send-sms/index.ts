import { errorMessage, json, preflight } from "../_shared/cors.ts";
import { AuthError, requireRole, serviceClient } from "../_shared/supabase.ts";
import { buildPenaltySms, deliverSms, type SmsLanguage } from "../_shared/sms.ts";

function one(value: unknown): any {
  return Array.isArray(value) ? value[0] : value;
}

Deno.serve(async (req) => {
  const options = preflight(req);
  if (options) return options;
  if (req.method !== "POST") return json({ error: "METHOD_NOT_ALLOWED" }, 405);

  try {
    const user = await requireRole(req, ["officer", "office_staff", "admin"]);
    const body = await req.json().catch(() => ({}));
    const penaltyId = typeof body.penalty_id === "string" ? body.penalty_id : "";
    if (!penaltyId) return json({ error: "PENALTY_ID_REQUIRED" }, 400);

    const service = serviceClient();
    const { data, error } = await service
      .from("penalties")
      .select(
        "id, reference_number, amount, penalty_date, status, language, officer_id, " +
          "drivers(full_name, phone, preferred_language), " +
          "penalty_offences(name_en, name_am), penalty_categories(name_en, name_am)",
      )
      .eq("id", penaltyId)
      .single();

    if (error || !data) return json({ error: "PENALTY_NOT_FOUND" }, 404);
    const penalty = data as any;
    if (user.role === "officer" && penalty.officer_id !== user.id) {
      return json({ error: "NOT_AUTHORIZED" }, 403);
    }
    if (penalty.status === "CANCELLED") {
      return json({ error: "PENALTY_CANCELLED" }, 409);
    }

    const driver = one(penalty.drivers);
    const offence = one(penalty.penalty_offences);
    const category = one(penalty.penalty_categories);
    if (!driver?.phone) return json({ error: "DRIVER_PHONE_MISSING" }, 422);

    const requestedLanguage = body.language;
    const language: SmsLanguage =
      requestedLanguage === "am" || requestedLanguage === "en"
        ? requestedLanguage
        : penalty.language === "am" || driver.preferred_language === "am"
          ? "am"
          : "en";

    const message = buildPenaltySms({
      reference: penalty.reference_number,
      driverName: driver.full_name,
      offence: language === "am" ? offence?.name_am : offence?.name_en,
      amount: Number(penalty.amount),
      penaltyDate: penalty.penalty_date,
      language,
    });

    const result = await deliverSms(driver.phone, message);
    const { data: log, error: logError } = await service
      .from("sms_logs")
      .insert({
        penalty_id: penalty.id,
        phone: driver.phone,
        message,
        provider: result.provider,
        status: result.status,
        error: result.error ?? null,
        sent_at: result.status === "failed" ? null : new Date().toISOString(),
      })
      .select("id, status, provider, sent_at")
      .single();

    if (logError) console.error("sms_logs insert failed", logError);

    if (result.status === "failed") {
      return json(
        {
          error: "SMS_SEND_FAILED",
          detail: result.error,
          provider: result.provider,
          log_id: log?.id ?? null,
        },
        502,
      );
    }

    return json({
      success: true,
      simulated: result.status === "simulated",
      provider: result.provider,
      status: result.status,
      phone: driver.phone,
      language,
      message,
      log_id: log?.id ?? null,
    });
  } catch (error) {
    if (error instanceof AuthError) return json({ error: error.message }, error.status);
    console.error(error);
    return json({ error: "SMS_SEND_FAILED", detail: errorMessage(error) }, 500);
  }
});
