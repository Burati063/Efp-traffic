// Chapa payment gateway adapter (v1 API).
// Simulation mode is used automatically when CHAPA_SECRET_KEY is not set.

export function chapaBase(): string {
  return Deno.env.get("CHAPA_API_BASE") ?? "https://api.chapa.co/v1";
}

export function chapaSecret(): string | null {
  const key = Deno.env.get("CHAPA_SECRET_KEY");
  return key && key.trim().length > 0 ? key : null;
}

export function chapaSimulation(): boolean {
  return chapaSecret() === null;
}

export interface ChapaInitInput {
  amount: number;
  tx_ref: string;
  callback_url?: string;
  return_url?: string;
  first_name?: string;
  last_name?: string;
  phone_number?: string;
  email?: string;
  title: string;
  description: string;
}

export interface ChapaInitResult {
  checkout_url: string;
  raw: unknown;
}

export async function chapaInitialize(input: ChapaInitInput): Promise<ChapaInitResult> {
  const secret = chapaSecret();
  if (!secret) {
    throw new Error("CHAPA_SECRET_KEY is not configured");
  }
  const payload: Record<string, unknown> = {
    amount: input.amount.toFixed(2),
    currency: "ETB",
    tx_ref: input.tx_ref,
    customization: { title: input.title, description: input.description },
  };
  if (input.callback_url) payload.callback_url = input.callback_url;
  if (input.return_url) payload.return_url = input.return_url;
  if (input.first_name) payload.first_name = input.first_name;
  if (input.last_name) payload.last_name = input.last_name;
  if (input.phone_number) payload.phone_number = input.phone_number;
  if (input.email) payload.email = input.email;

  const res = await fetch(`${chapaBase()}/transaction/initialize`, {
    method: "POST",
    headers: {
      Authorization: `Bearer ${secret}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify(payload),
  });
  const body = await res.json().catch(() => ({}));
  const checkoutUrl = body?.data?.checkout_url;
  if (!res.ok || body?.status !== "success" || typeof checkoutUrl !== "string") {
    throw new Error(`Chapa initialize failed: ${JSON.stringify(body?.message ?? body)}`);
  }
  return { checkout_url: checkoutUrl, raw: body };
}

export interface ChapaVerifyResult {
  verified: boolean;
  status: string;
  data: Record<string, unknown> | null;
  raw: unknown;
}

export async function chapaVerify(txRef: string): Promise<ChapaVerifyResult> {
  const secret = chapaSecret();
  if (!secret) {
    throw new Error("CHAPA_SECRET_KEY is not configured");
  }
  const res = await fetch(`${chapaBase()}/transaction/verify/${encodeURIComponent(txRef)}`, {
    method: "GET",
    headers: { Authorization: `Bearer ${secret}` },
  });
  const body = await res.json().catch(() => ({}));
  const data = (body?.data ?? null) as Record<string, unknown> | null;
  const verified = res.ok && body?.status === "success" && data?.status === "success";
  return {
    verified,
    status: String(data?.status ?? body?.status ?? "failed"),
    data,
    raw: body,
  };
}
