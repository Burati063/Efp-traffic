import { errorMessage, json, preflight } from "../_shared/cors.ts";
import { AuthError, requireRole, serviceClient } from "../_shared/supabase.ts";

const STAFF_ROLES = ["officer", "office_staff", "admin"];

function normalizePhone(input: unknown): string | null {
  if (input === null || input === undefined || String(input).trim() === "") return null;
  let digits = String(input).replace(/\D/g, "");
  if (digits.startsWith("251")) digits = digits.slice(3);
  else if (digits.startsWith("0")) digits = digits.slice(1);
  if (!/^[79]\d{8}$/.test(digits)) {
    throw new Error("INVALID_PHONE");
  }
  return "+251" + digits;
}

function officerEmail(policeId: string): string {
  return `${policeId.replace(/[^a-zA-Z0-9]/g, "").toLowerCase()}@officer.efp.local`;
}

function normalizePoliceId(input: unknown): string {
  return String(input ?? "").trim().toUpperCase();
}

Deno.serve(async (req) => {
  const options = preflight(req);
  if (options) return options;
  if (req.method !== "POST") return json({ error: "METHOD_NOT_ALLOWED" }, 405);

  try {
    const caller = await requireRole(req, ["admin"]);
    const service = serviceClient();
    const body = await req.json().catch(() => ({}));
    const action = String(body.action ?? "");

    if (action === "create") {
      const role = String(body.role ?? "");
      if (!STAFF_ROLES.includes(role)) return json({ error: "INVALID_ROLE" }, 400);

      const fullName = String(body.full_name ?? "").trim();
      if (fullName.length < 2) return json({ error: "FULL_NAME_REQUIRED" }, 400);
      const password = String(body.password ?? "");
      if (password.length < 8) return json({ error: "PASSWORD_MIN_8" }, 400);

      let phone: string | null;
      try {
        phone = normalizePhone(body.phone);
      } catch {
        return json({ error: "INVALID_PHONE" }, 400);
      }
      const preferredLanguage = body.preferred_language === "am" ? "am" : "en";
      let policeId: string | null = null;
      let email = "";

      if (role === "officer") {
        policeId = normalizePoliceId(body.police_id);
        if (!policeId) return json({ error: "POLICE_ID_REQUIRED" }, 400);
        const { data: existing } = await service
          .from("profiles")
          .select("id")
          .eq("police_id", policeId)
          .maybeSingle();
        if (existing) return json({ error: "POLICE_ID_TAKEN" }, 409);
        email = officerEmail(policeId);
      } else {
        email = String(body.email ?? "").trim().toLowerCase();
        if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
          return json({ error: "VALID_EMAIL_REQUIRED" }, 400);
        }
      }

      const created = await service.auth.admin.createUser({
        email,
        password,
        email_confirm: true,
        user_metadata: {
          full_name: fullName,
          phone,
          preferred_language: preferredLanguage,
        },
      });
      if (created.error || !created.data.user) {
        const message = created.error?.message ?? "USER_CREATE_FAILED";
        const status = /already|registered|exists/i.test(message) ? 409 : 400;
        return json({ error: status === 409 ? "EMAIL_TAKEN" : "USER_CREATE_FAILED", detail: message }, status);
      }

      const userId = created.data.user.id;
      const { data: profile, error: profileError } = await service
        .from("profiles")
        .update({
          role,
          full_name: fullName,
          phone,
          police_id: policeId,
          preferred_language: preferredLanguage,
          is_active: true,
        })
        .eq("id", userId)
        .select("*")
        .single();

      if (profileError || !profile) {
        await service.auth.admin.deleteUser(userId).catch(() => undefined);
        return json({ error: "PROFILE_CREATE_FAILED", detail: profileError?.message }, 500);
      }
      return json({ user: profile, login_email: email }, 201);
    }

    if (action === "update") {
      const id = String(body.id ?? "");
      if (!id) return json({ error: "USER_ID_REQUIRED" }, 400);
      const { data: existing, error: findError } = await service
        .from("profiles")
        .select("*")
        .eq("id", id)
        .single();
      if (findError || !existing) return json({ error: "USER_NOT_FOUND" }, 404);

      const role = body.role === undefined ? existing.role : String(body.role);
      if (!STAFF_ROLES.includes(role)) return json({ error: "INVALID_ROLE" }, 400);
      if (id === caller.id && role !== "admin") {
        return json({ error: "CANNOT_CHANGE_OWN_ROLE" }, 400);
      }

      const fullName = body.full_name === undefined ? existing.full_name : String(body.full_name).trim();
      if (fullName.length < 2) return json({ error: "FULL_NAME_REQUIRED" }, 400);
      let phone: string | null;
      try {
        phone = body.phone === undefined ? existing.phone : normalizePhone(body.phone);
      } catch {
        return json({ error: "INVALID_PHONE" }, 400);
      }
      const policeId = role === "officer"
        ? normalizePoliceId(body.police_id ?? existing.police_id)
        : null;
      if (role === "officer" && !policeId) return json({ error: "POLICE_ID_REQUIRED" }, 400);
      if (policeId && policeId !== existing.police_id) {
        const { data: taken } = await service
          .from("profiles")
          .select("id")
          .eq("police_id", policeId)
          .neq("id", id)
          .maybeSingle();
        if (taken) return json({ error: "POLICE_ID_TAKEN" }, 409);
      }
      const preferredLanguage = body.preferred_language === "am" ? "am"
        : body.preferred_language === "en" ? "en" : existing.preferred_language;

      const { data: profile, error } = await service
        .from("profiles")
        .update({
          role,
          full_name: fullName,
          phone,
          police_id: policeId,
          preferred_language: preferredLanguage,
        })
        .eq("id", id)
        .select("*")
        .single();
      if (error) return json({ error: "USER_UPDATE_FAILED", detail: error.message }, 400);
      return json({ user: profile });
    }

    if (action === "set_active") {
      const id = String(body.id ?? "");
      const isActive = body.is_active === true;
      if (!id) return json({ error: "USER_ID_REQUIRED" }, 400);
      if (id === caller.id && !isActive) {
        return json({ error: "CANNOT_DEACTIVATE_SELF" }, 400);
      }
      const { data: profile, error } = await service
        .from("profiles")
        .update({ is_active: isActive })
        .eq("id", id)
        .select("*")
        .single();
      if (error || !profile) return json({ error: "USER_UPDATE_FAILED", detail: error?.message }, 400);

      // Ban/unban the auth account as a second layer. RLS already checks is_active.
      const banned = await service.auth.admin.updateUserById(id, {
        ban_duration: isActive ? "none" : "876000h",
      });
      if (banned.error) console.warn("auth ban update failed", banned.error.message);
      return json({ user: profile });
    }

    if (action === "reset_password") {
      const id = String(body.id ?? "");
      const password = String(body.password ?? "");
      if (!id) return json({ error: "USER_ID_REQUIRED" }, 400);
      if (password.length < 8) return json({ error: "PASSWORD_MIN_8" }, 400);
      const { error } = await service.auth.admin.updateUserById(id, { password });
      if (error) return json({ error: "PASSWORD_RESET_FAILED", detail: error.message }, 400);
      return json({ success: true });
    }

    return json({ error: "UNKNOWN_ACTION" }, 400);
  } catch (error) {
    if (error instanceof AuthError) return json({ error: error.message }, error.status);
    console.error(error);
    return json({ error: "ADMIN_USER_FAILED", detail: errorMessage(error) }, 500);
  }
});
