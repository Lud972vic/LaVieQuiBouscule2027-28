// Webhook Resend : vérifie la signature Svix et journalise les événements.
//
// Secrets attendus : RESEND_WEBHOOK_SECRET (whsec_...).
import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { createClient } from "npm:@supabase/supabase-js@2.49.1";

const encoder = new TextEncoder();

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

function base64Bytes(value: string): Uint8Array {
  const binary = atob(value);
  const bytes = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) bytes[i] = binary.charCodeAt(i);
  return bytes;
}

async function validSignature(
  req: Request,
  body: string,
  secret: string,
): Promise<boolean> {
  const id = req.headers.get("svix-id");
  const timestamp = req.headers.get("svix-timestamp");
  const signatures = req.headers.get("svix-signature");
  if (!id || !timestamp || !signatures) return false;

  const now = Math.floor(Date.now() / 1000);
  if (Math.abs(now - Number(timestamp)) > 300) return false;

  const key = await crypto.subtle.importKey(
    "raw",
    base64Bytes(secret.replace(/^whsec_/, "")),
    { name: "HMAC", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const digest = await crypto.subtle.sign(
    "HMAC",
    key,
    encoder.encode(`${id}.${timestamp}.${body}`),
  );
  const expected = btoa(
    String.fromCharCode(...new Uint8Array(digest)),
  );

  return signatures.split(" ").some((part) => {
    const [version, value] = part.split(",");
    return version === "v1" && value === expected;
  });
}

serve(async (req) => {
  if (req.method !== "POST") return json({ error: "Method not allowed" }, 405);

  const secret = Deno.env.get("RESEND_WEBHOOK_SECRET");
  if (!secret) return json({ error: "Resend non configuré" }, 500);

  const body = await req.text();
  if (!(await validSignature(req, body, secret))) {
    return json({ error: "Signature invalide" }, 400);
  }

  let event: any;
  try {
    event = JSON.parse(body);
  } catch {
    return json({ error: "JSON invalide" }, 400);
  }

  const data = event.data ?? {};
  const to = Array.isArray(data.to) ? data.to[0] : data.to;
  const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
  const admin = createClient(supabaseUrl, serviceKey);

  const { error } = await admin.from("email_delivery_events").insert({
    provider: "resend",
    event_type: event.type ?? "unknown",
    email_id: data.email_id ?? null,
    recipient: to ?? null,
    subject: data.subject ?? null,
    occurred_at: event.created_at ?? new Date().toISOString(),
    payload: event,
  });

  if (error) {
    console.error(error);
    return json({ error: "Journalisation impossible" }, 500);
  }
  return json({ received: true });
});
