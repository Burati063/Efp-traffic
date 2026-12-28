// SMS delivery. Uses AfroMessage when SMS_PROVIDER=afromessage and credentials
// exist; otherwise runs in simulation mode and logs the message so it can be
// viewed in the admin SMS log and in the citizen app (for the same phone).

export type SmsLanguage = "en" | "am";

export interface SmsPayload {
  reference: string;
  driverName: string;
  offence: string;
  amount: number;
  penaltyDate: string;
  language: SmsLanguage;
}

export function buildPenaltySms(p: SmsPayload): string {
  const amount = p.amount.toFixed(2);
  // Offence names in the catalogue often end with a full stop; remove it so
  // the message never contains a doubled stop ("vehicle.. Fine").
  const offence = p.offence.replace(/[\s.።]+$/u, "");
  if (p.language === "am") {
    return `የኢፌዴሪ ፖሊስ ትራፊክ፡ የቅጣት ማጣቀሻ ${p.reference}። አሽከርካሪ፡ ${p.driverName}። ጥፋት፡ ${offence}። ቅጣት፡ ${amount} ብር። ቀን፡ ${p.penaltyDate}። በEFP Traffic መተግበሪያ ወይም በትራፊክ ፖሊስ ቢሮ ይክፈሉ።`;
  }
  return `EFP Traffic: Penalty ref ${p.reference}. Driver: ${p.driverName}. Offence: ${offence}. Fine: ETB ${amount}. Date: ${p.penaltyDate}. Pay in the EFP Traffic app or at a Traffic Police office.`;
}

export interface SmsResult {
  provider: string;
  status: "sent" | "simulated" | "failed";
  error?: string;
}

export async function deliverSms(phone: string, message: string): Promise<SmsResult> {
  // When SMS_PROVIDER is not set, send real SMS as soon as the AfroMessage
  // key exists; otherwise stay in simulation mode.
  const configured = (Deno.env.get("SMS_PROVIDER") ?? "").trim().toLowerCase();
  const apiKeyValue = (Deno.env.get("AFROMESSAGE_API_KEY") ?? "").trim();
  const provider = configured || (apiKeyValue ? "afromessage" : "simulation");

  if (provider === "simulation") {
    return { provider: "simulation", status: "simulated" };
  }

  if (provider === "afromessage") {
    const apiKey = apiKeyValue;
    if (!apiKey) {
      return { provider: "afromessage", status: "failed", error: "AFROMESSAGE_API_KEY is missing" };
    }
    try {
      const res = await fetch("https://api.afromessage.com/api/send", {
        method: "POST",
        headers: {
          Authorization: `Bearer ${apiKey}`,
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          to: phone,
          message,
          sender: Deno.env.get("AFROMESSAGE_SENDER") ?? undefined,
          from: Deno.env.get("AFROMESSAGE_FROM") ?? undefined,
        }),
      });
      const body = await res.json().catch(() => ({}));
      if (res.ok && body?.acknowledge === "success") {
        return { provider: "afromessage", status: "sent" };
      }
      return {
        provider: "afromessage",
        status: "failed",
        error: `AfroMessage error (${res.status}): ${JSON.stringify(body?.response ?? body)}`,
      };
    } catch (error) {
      return { provider: "afromessage", status: "failed", error: String(error) };
    }
  }

  return { provider, status: "failed", error: `Unsupported SMS_PROVIDER: ${provider}` };
}
