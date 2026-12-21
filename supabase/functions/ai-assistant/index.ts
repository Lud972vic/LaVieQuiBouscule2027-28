// Assistant IA locale (D-73). Aucun appel cloud.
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
    const { data: userData, error: userError } = await userClient.auth.getUser();
    if (userError || !userData.user) return json({ error: "Non authentifié" }, 401);

    const admin = createClient(supabaseUrl, serviceKey);
    const { data: rows } = await admin
      .from("app_settings")
      .select("key, value")
      .in("key", ["ai_enabled", "ai_provider", "ollama_url", "ollama_chat_model", "lmstudio_url", "lmstudio_chat_model"]);
    const settings = Object.fromEntries((rows ?? []).map((r) => [r.key, r.value]));

    if (settings.ai_enabled !== "true") {
      return json({ error: "L'IA locale est désactivée." }, 503);
    }

    const { error: quotaError } = await userClient.rpc("consume_ai_quota");
    if (quotaError) {
      const message = String(quotaError.message ?? quotaError);
      return json(
        { error: message.includes("Quota") ? "Quota IA quotidien atteint." : "Quota IA indisponible." },
        message.includes("Quota") ? 429 : 500,
      );
    }

    const payload = await req.json();
    const messages = Array.isArray(payload.messages) ? payload.messages : [];
    const safeMessages = messages
      .slice(-8)
      .map((m: any) => ({
        role: m.role === "assistant" ? "assistant" : "user",
        content: String(m.content ?? "").slice(0, 4000),
      }))
      .filter((m: any) => m.content.length > 0);

    const provider = settings.ai_provider ?? "lmstudio";
    const lastUser = safeMessages
      .filter((m: any) => m.role === "user")
      .slice(-1)[0]?.content ?? "";
    let faqContext = "";
    try {
      const { data: faq } = await userClient.rpc("search_faq", {
        p_query: lastUser,
        p_limit: 4,
      });
      if (Array.isArray(faq) && faq.length > 0) {
        faqContext = "\n\nBase de connaissances FAQ (réponds à partir de ces "
          + "éléments ; si la réponse n'y est pas, dis-le clairement) :\n"
          + faq.map((f: any) => `Q: ${f.question}\nR: ${f.answer}`).join("\n\n");
      }
    } catch (_) {
      // La FAQ est optionnelle : l'assistant peut répondre sans elle.
    }

    const systemMessage = {
      role: "system",
      content:
        "Tu es l'assistant local de La vie qui bouscule, un espace "
        + "familial privé. Réponds en français, avec prudence et "
        + "bienveillance. Ne prétends pas remplacer un professionnel "
        + "de santé ou un juriste. N'invente pas de souvenirs."
        + faqContext,
    };

    let model = settings.lmstudio_chat_model ?? "local-model";
    let response: Response;
    if (provider === "ollama") {
      const ollamaUrl = (settings.ollama_url ?? "http://host.docker.internal:11434")
        .replace(/\/$/, "");
      model = settings.ollama_chat_model ?? "llama3.1";
      response = await fetch(`${ollamaUrl}/api/chat`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          model,
          stream: false,
          messages: [systemMessage, ...safeMessages],
        }),
        signal: AbortSignal.timeout(60000),
      });
    } else {
      const base = (settings.lmstudio_url ?? "http://host.docker.internal:1234/v1")
        .replace(/\/$/, "");
      response = await fetch(`${base}/chat/completions`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          model,
          stream: false,
          temperature: 0.3,
          messages: [systemMessage, ...safeMessages],
        }),
        signal: AbortSignal.timeout(60000),
      });
    }

    if (!response.ok) {
      return json(
        { error: provider === "ollama" ? "Ollama ne répond pas correctement." : "LM Studio ne répond pas correctement." },
        502,
      );
    }
    const data = await response.json();
    const answer = provider === "ollama"
      ? data?.message?.content
      : data?.choices?.[0]?.message?.content;
    if (!answer) return json({ error: "Réponse IA vide." }, 502);
    return json({ answer, model });
  } catch (error) {
    console.error(error);
    return json({ error: "Assistant local indisponible." }, 500);
  }
});
