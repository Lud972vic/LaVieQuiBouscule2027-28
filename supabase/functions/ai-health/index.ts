// Santé des services IA locaux (Ollama / Whisper).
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

async function reachable(url: string): Promise<boolean> {
  try {
    const response = await fetch(url, { signal: AbortSignal.timeout(4000) });
    return response.status < 500;
  } catch {
    return false;
  }
}

serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "Method not allowed" }, 405);

  const authHeader = req.headers.get("Authorization") ?? "";
  const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
  const anonKey = Deno.env.get("SUPABASE_ANON_KEY")!;
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
  const userClient = createClient(supabaseUrl, anonKey, {
    global: { headers: { Authorization: authHeader } },
  });
  const { data: userData } = await userClient.auth.getUser();
  if (!userData.user) return json({ error: "Non authentifié" }, 401);

  const admin = createClient(supabaseUrl, serviceKey);
  const { data: rows } = await admin
    .from("app_settings")
    .select("key, value")
    .in("key", ["ai_enabled", "ai_provider", "ollama_url", "lmstudio_url", "whisper_url"]);
  const settings = Object.fromEntries((rows ?? []).map((r) => [r.key, r.value]));

  const provider = settings.ai_provider ?? "lmstudio";
  const llmUrl = provider === "ollama"
    ? (settings.ollama_url ?? "").replace(/\/$/, "") + "/api/tags"
    : (settings.lmstudio_url ?? "").replace(/\/$/, "") + "/models";
  const whisperUrl = settings.whisper_url ?? "";
  const [llm, whisper] = await Promise.all([
    llmUrl !== "/api/tags" && llmUrl !== "/models" ? reachable(llmUrl) : Promise.resolve(false),
    whisperUrl ? reachable(whisperUrl) : Promise.resolve(false),
  ]);

  return json({
    enabled: settings.ai_enabled === "true",
    llm,
    whisper,
  });
});
