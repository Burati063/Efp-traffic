import { errorMessage, json, preflight } from "../_shared/cors.ts";
import { AuthError, requireRole, userClient } from "../_shared/supabase.ts";

Deno.serve(async (req) => {
  const options = preflight(req);
  if (options) return options;
  if (req.method !== "POST") return json({ error: "METHOD_NOT_ALLOWED" }, 405);

  try {
    await requireRole(req, ["officer", "office_staff", "admin"]);
    const client = userClient(req);
    const { data, error } = await client.rpc("generate_penalty_reference");
    if (error) return json({ error: "REFERENCE_GENERATION_FAILED", detail: error.message }, 400);
    return json({ reference_number: data });
  } catch (error) {
    if (error instanceof AuthError) return json({ error: error.message }, error.status);
    console.error(error);
    return json({ error: "REFERENCE_GENERATION_FAILED", detail: errorMessage(error) }, 500);
  }
});
