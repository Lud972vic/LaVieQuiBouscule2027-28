// Synthèse vocale locale Kokoro (texte -> audio).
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

function base64(bytes: Uint8Array): string {
  let binary = "";
  const chunk = 0x8000;
  for (let i = 0; i < bytes.length; i += chunk) {
    binary += String.fromCharCode(...bytes.subarray(i, i + chunk));
  }
  return btoa(binary);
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

    const payload = await req.json();
    const text = String(payload.text ?? "").slice(0, 2000).trim();
    if (text.length < 2) return json({ error: "Texte trop court" }, 400);

    const admin = createClient(supabaseUrl, serviceKey);
    const { data: rows } = await admin
      .from("app_settings")
      .select("key, value")
      .in("key", ["tts_enabled", "kokoro_url", "kokoro_model", "kokoro_voice"]);
    const settings = Object.fromEntries((rows ?? []).map((r) => [r.key, r.value]));
    if (settings.tts_enabled !== "true") {
      return json({ error: "La synthèse vocale est désactivée." }, 503);
    }

    const base = (settings.kokoro_url ?? "http://kokoro:8880/v1").replace(/\/$/, "");
    const response = await fetch(`${base}/audio/speech`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        model: settings.kokoro_model ?? "kokoro",
        input: text,
        voice: settings.kokoro_voice ?? "ff_siwis",
        response_format: "mp3",
      }),
      signal: AbortSignal.timeout(60000),
    });
    if (!response.ok) return json({ error: "Kokoro ne répond pas." }, 502);
    const bytes = new Uint8Array(await response.arrayBuffer());
    return json({ audio_base64: base64(bytes), mime: "audio/mpeg" });
  } catch (error) {
    console.error(error);
    return json({ error: "Synthèse vocale indisponible." }, 500);
  }
});
