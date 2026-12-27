import { createClient, type SupabaseClient } from "@supabase/supabase-js";

export function serviceClient(): SupabaseClient {
  const url = Deno.env.get("SUPABASE_URL");
  const key = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!url || !key) {
    throw new Error("Missing SUPABASE_URL or SUPABASE_SERVICE_ROLE_KEY");
  }
  return createClient(url, key, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
}

export function userClient(req: Request): SupabaseClient {
  const url = Deno.env.get("SUPABASE_URL");
  const anonKey = Deno.env.get("SUPABASE_ANON_KEY");
  if (!url || !anonKey) {
    throw new Error("Missing SUPABASE_URL or SUPABASE_ANON_KEY");
  }
  const authorization = req.headers.get("Authorization") ?? "";
  return createClient(url, anonKey, {
    auth: { persistSession: false, autoRefreshToken: false },
    global: { headers: { Authorization: authorization } },
  });
}

export async function requireUser(req: Request): Promise<{ id: string; email?: string }> {
  const client = userClient(req);
  const { data, error } = await client.auth.getUser();
  if (error || !data.user) {
    throw new AuthError("UNAUTHENTICATED", 401);
  }
  return { id: data.user.id, email: data.user.email ?? undefined };
}

export class AuthError extends Error {
  status: number;
  constructor(message: string, status = 403) {
    super(message);
    this.status = status;
  }
}

export async function requireRole(
  req: Request,
  allowed: string[],
): Promise<{ id: string; email?: string; role: string }> {
  const user = await requireUser(req);
  const service = serviceClient();
  const { data: profile, error } = await service
    .from("profiles")
    .select("id, role, is_active")
    .eq("id", user.id)
    .single();
  if (error || !profile || !profile.is_active || !allowed.includes(profile.role)) {
    throw new AuthError("NOT_AUTHORIZED", 403);
  }
  return { ...user, role: profile.role };
}
