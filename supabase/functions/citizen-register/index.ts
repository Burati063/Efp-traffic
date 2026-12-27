import { errorMessage, json, preflight } from "../_shared/cors.ts";
import { serviceClient } from "../_shared/supabase.ts";

// Public self-registration for drivers (citizens). New accounts are always
// created with the "citizen" role. A pseudo email is used so sign-in works with
// phone number + password without requiring an email inbox or OTP provider.

function normalizePhone(input: unknown): string | null {
  const digitsRaw = String(input ?? "").replace(/\D/g, "");
  let local = "";
  if (digitsRaw.startsWith("251")) local = "0" + digitsRaw.slice(3);
  else if (digitsRaw.startsWith("0")) local = digitsRaw;
  else if (/^[79]\d{8}$/.test(digitsRaw)) local = "0" + digitsRaw;
  if (!/^0[79]\d{8}$/.test(local)) return null;
  return local;
}

Deno.serve(async (req) => {
  const options = preflight(req);
  if (options) return options;
  if (req.method !== "POST") return json({ error: "METHOD_NOT_ALLOWED" }, 405);

  try {
    const body = await req.json().catch(() => ({}));
    const fullName = String(body.full_name ?? "").trim();
    const localPhone = normalizePhone(body.phone);
    const password = String(body.password ?? "");
    const preferredLanguage = body.preferred_language === "am" ? "am" : "en";

    if (fullName.length < 2) return json({ error: "FULL_NAME_REQUIRED" }, 400);
    if (!localPhone) return json({ error: "INVALID_PHONE" }, 400);
    if (password.length < 8) return json({ error: "PASSWORD_MIN_8" }, 400);

    const international = "+251" + localPhone.slice(1);
    const email = `${localPhone}@citizen.efp.local`;
    const service = serviceClient();

    const { data: existing } = await service
      .from("profiles")
      .select("id")
      .eq("phone", international)
      .limit(1);
    if (existing && existing.length > 0) {
      return json({ error: "PHONE_TAKEN" }, 409);
    }

    const created = await service.auth.admin.createUser({
      email,
      password,
      email_confirm: true,
      user_metadata: {
        full_name: fullName,
        phone: international,
        preferred_language: preferredLanguage,
      },
    });
    if (created.error || !created.data.user) {
      const message = created.error?.message ?? "USER_CREATE_FAILED";
      const status = /already|registered|exists/i.test(message) ? 409 : 400;
      return json(
        { error: status === 409 ? "PHONE_TAKEN" : "USER_CREATE_FAILED", detail: message },
        status,
      );
    }

    const userId = created.data.user.id;
    const { data: profile, error: profileError } = await service
      .from("profiles")
      .update({
        role: "citizen",
        full_name: fullName,
        phone: international,
        preferred_language: preferredLanguage,
        is_active: true,
      })
      .eq("id", userId)
      .select("id, role, full_name, phone, preferred_language, is_active")
      .single();

    if (profileError || !profile) {
      await service.auth.admin.deleteUser(userId).catch(() => undefined);
      return json({ error: "PROFILE_CREATE_FAILED", detail: profileError?.message }, 500);
    }

    return json({ login_email: email, profile }, 201);
  } catch (error) {
    console.error(error);
    return json({ error: "REGISTRATION_FAILED", detail: errorMessage(error) }, 500);
  }
});
