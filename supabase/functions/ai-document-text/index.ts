// Extraction de texte d'un PDF ou fichier texte pour Kokoro.
import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { createClient } from "npm:@supabase/supabase-js@2.49.1";
import { extractText, getDocumentProxy } from "npm:unpdf@3.1.0";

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
    const userClient = createClient(supabaseUrl, anonKey, {
      global: { headers: { Authorization: authHeader } },
    });
    const { data: userData } = await userClient.auth.getUser();
    if (!userData.user) return json({ error: "Non authentifié" }, 401);

    const payload = await req.json();
    if (!payload.file_base64) return json({ error: "Fichier manquant" }, 400);
    const bytes = bytesFromBase64(payload.file_base64);
    const mime = String(payload.mime ?? "").toLowerCase();
    const name = String(payload.filename ?? "").toLowerCase();

    let text = "";
    if (mime === "application/pdf" || name.endsWith(".pdf")) {
      const pdf = await getDocumentProxy(bytes);
      const result = await extractText(pdf, { mergePages: true });
      text = Array.isArray(result.text) ? result.text.join("\n") : result.text;
    } else if (mime.startsWith("text/") || name.endsWith(".txt") ||
               name.endsWith(".md") || name.endsWith(".csv") ||
               name.endsWith(".json")) {
      text = new TextDecoder().decode(bytes);
    } else {
      return json({ error: "Format non pris en charge pour la lecture." }, 415);
    }

    text = text.replace(/\s+\n/g, "\n").trim().slice(0, 20000);
    if (text.length < 2) {
      return json({ error: "Aucun texte lisible dans ce fichier." }, 422);
    }
    return json({ text });
  } catch (error) {
    console.error(error);
    return json({ error: "Extraction du texte impossible." }, 500);
  }
});
