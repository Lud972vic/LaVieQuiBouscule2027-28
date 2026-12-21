// Transcription locale via un serveur Whisper compatible OpenAI.
import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { createClient } from "npm:@supabase/supabase-js@2.49.1";

const cors = {
  "Access-Control-Allow-Origin": Deno.env.get("APP_ORIGIN") ?? "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...cors, "Content-Type": "application/json" },
  });
}

function bytesFromBase64(value: string): Uint8Array {
  const binary = atob(value);
  const bytes = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) bytes[i] = binary.charCodeAt(i);
  return bytes;
}

serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "Method not allowed" }, 405);

  try {
    const authHeader = req.headers.get("Authorization") ?? "";
    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY")!;
    const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
    const userClient = createClient(supabaseUrl, anonKey, {
      global: { headers: { Authorization: authHeader } },
    });
    const { data: userData } = await userClient.auth.getUser();
    if (!userData.user) return json({ error: "Non authentifié" }, 401);

    const { error: quotaError } = await userClient.rpc("consume_ai_quota");
    if (quotaError) {
      const message = String(quotaError.message ?? quotaError);
      return json(
        { error: message.includes("Quota") ? "Quota IA quotidien atteint." : "Quota IA indisponible." },
        message.includes("Quota") ? 429 : 500,
      );
    }

    const admin = createClient(supabaseUrl, serviceKey);
    const { data: rows } = await admin
      .from("app_settings")
      .select("key, value")
      .in("key", ["ai_enabled", "whisper_url"]);
    const settings = Object.fromEntries((rows ?? []).map((r) => [r.key, r.value]));
    if (settings.ai_enabled !== "true" || !settings.whisper_url) {
      return json({ error: "Whisper local n'est pas configuré." }, 503);
    }

    const payload = await req.json();
    if (!payload.audio_base64) return json({ error: "Audio manquant" }, 400);
    const bytes = bytesFromBase64(payload.audio_base64);
    const form = new FormData();
    form.append(
      "file",
      new Blob([bytes], { type: payload.mime ?? "audio/webm" }),
      payload.filename ?? "audio.webm",
    );
    form.append("model", "whisper-1");

    const response = await fetch(settings.whisper_url, {
      method: "POST",
      body: form,
      signal: AbortSignal.timeout(120000),
    });
    if (!response.ok) return json({ error: "Whisper ne répond pas." }, 502);
    const data = await response.json();
    return json({ text: data.text ?? "" });
  } catch (error) {
    console.error(error);
    return json({ error: "Transcription indisponible." }, 500);
  }
});
