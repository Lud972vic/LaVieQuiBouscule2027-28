// Inscription à la beta privée (phase 1).
//
// Le code beta est vérifié côté serveur (SHA-256), puis le compte est créé
// avec l'API admin et reçoit 180 jours de Premium offerts. Aucun paiement.
//
// Secret attendu : BETA_TRIAL_DAYS (optionnel, défaut 180).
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

async function sha256Hex(value: string): Promise<string> {
  const digest = await crypto.subtle.digest(
    "SHA-256",
    new TextEncoder().encode(value),
  );
  return [...new Uint8Array(digest)]
    .map((byte) => byte.toString(16).padStart(2, "0"))
    .join("");
}

serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "Method not allowed" }, 405);

  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
    const admin = createClient(supabaseUrl, serviceKey);

    const payload = await req.json().catch(() => ({}));
    const email = String(payload.email ?? "").trim().toLowerCase();
    const password = String(payload.password ?? "");
    const displayName = String(payload.display_name ?? "").trim();
    const code = String(payload.code ?? "").trim();

    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
      return json({ error: "Adresse e-mail invalide." }, 400);
    }
    if (password.length < 8) {
      return json({ error: "Le mot de passe doit contenir au moins 8 caractères." }, 400);
    }
    if (displayName.length < 2 || displayName.length > 80) {
      return json({ error: "Le prénom doit contenir entre 2 et 80 caractères." }, 400);
    }
    if (!code) {
      return json({ error: "Code beta manquant." }, 400);
    }

    const { data: setting, error: settingError } = await admin
      .from("app_settings")
      .select("value")
      .eq("key", "beta_access_code_hash")
      .maybeSingle();

    if (settingError || !setting?.value) {
      return json({ error: "La beta privée est fermée." }, 503);
    }

    const codeHash = await sha256Hex(code);
    if (codeHash !== setting.value) {
      return json({ error: "Code beta invalide." }, 403);
    }

    const { data: created, error: createError } = await admin.auth.admin
      .createUser({
        email,
        password,
        email_confirm: true,
        user_metadata: { display_name: displayName },
      });

    if (createError || !created.user) {
      const message = createError?.message ?? "";
      if (/already|registered|exists/i.test(message)) {
        return json({ error: "Un compte existe déjà avec cette adresse." }, 409);
      }
      console.error("beta-signup createUser", message);
      return json({ error: "Création du compte impossible." }, 400);
    }

    const trialDays = Number(Deno.env.get("BETA_TRIAL_DAYS") ?? "180");
    const now = new Date();
    const end = new Date(now.getTime() + trialDays * 86_400_000);

    const { error: subError } = await admin.from("subscriptions").upsert(
      {
        user_id: created.user.id,
        plan: "premium",
        status: "active",
        current_period_start: now.toISOString(),
        current_period_end: end.toISOString(),
        grant_reason: "beta",
        granted_at: now.toISOString(),
        cancel_at_period_end: false,
        updated_at: now.toISOString(),
      },
      { onConflict: "user_id" },
    );

    if (subError) {
      console.error("beta-signup subscription", subError.message);
      await admin.auth.admin.deleteUser(created.user.id);
      return json({ error: "Activation de la beta impossible." }, 500);
    }

    return json({ ok: true, user_id: created.user.id, trial_days: trialDays }, 201);
  } catch (error) {
    console.error(error);
    return json({ error: "Inscription beta impossible." }, 500);
  }
});
