// Synchronise un abonnement local depuis Stripe (admin, AAL2 requis).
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

function jwtPayload(token: string): Record<string, unknown> {
  const part = token.split(".")[1] ?? "";
  const normalized = part.replace(/-/g, "+").replace(/_/g, "/");
  return JSON.parse(atob(normalized));
}

serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "Method not allowed" }, 405);

  try {
    const authHeader = req.headers.get("Authorization") ?? "";
    const token = authHeader.replace(/^Bearer\s+/i, "");
    const claims = jwtPayload(token);
    if (claims.aal !== "aal2") {
      return json({ error: "Double authentification admin requise." }, 403);
    }
    const iat = Number(claims.iat ?? 0);
    if (!iat || Math.floor(Date.now() / 1000) - iat > 1800) {
      return json({ error: "Session admin expirée." }, 403);
    }

    const url = Deno.env.get("SUPABASE_URL")!;
    const anon = Deno.env.get("SUPABASE_ANON_KEY")!;
    const service = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
    const userClient = createClient(url, anon, {
      global: { headers: { Authorization: authHeader } },
    });
    const { data: userData } = await userClient.auth.getUser();
    if (!userData.user) return json({ error: "Non authentifié" }, 401);

    const admin = createClient(url, service);
    const { data: profile } = await admin
      .from("profiles")
      .select("is_admin")
      .eq("id", userData.user.id)
      .maybeSingle();
    if (!profile?.is_admin) return json({ error: "Accès refusé" }, 403);

    const payload = await req.json();
    const userId = String(payload.user_id ?? "");
    if (!userId) return json({ error: "user_id manquant" }, 400);

    const { data: customer } = await admin
      .from("stripe_customers")
      .select("customer_id")
      .eq("user_id", userId)
      .maybeSingle();
    if (!customer?.customer_id) {
      return json({ error: "Aucun client Stripe pour cet utilisateur." }, 404);
    }

    const stripeKey = Deno.env.get("STRIPE_SECRET_KEY");
    if (!stripeKey) return json({ error: "Clé Stripe absente." }, 500);

    const response = await fetch(
      `https://api.stripe.com/v1/subscriptions?customer=${encodeURIComponent(customer.customer_id)}&status=all&limit=10`,
      { headers: { Authorization: `Bearer ${stripeKey}` } },
    );
    const stripe = await response.json();
    if (!response.ok) {
      return json({ error: stripe.error?.message ?? "Erreur Stripe." }, 502);
    }

    const sub = stripe.data?.[0];
    if (!sub) return json({ ok: true, synced: false, message: "Aucun abonnement Stripe." });

    const item = sub.items?.data?.[0];
    const periodStart = sub.current_period_start ?? item?.current_period_start;
    const periodEnd = sub.current_period_end ?? item?.current_period_end;
    const { error } = await admin.from("subscriptions").upsert({
      user_id: userId,
      stripe_customer_id: customer.customer_id,
      stripe_subscription_id: sub.id,
      plan: "premium",
      status: sub.status,
      price_id: item?.price?.id ?? null,
      current_period_start: periodStart
        ? new Date(periodStart * 1000).toISOString()
        : null,
      current_period_end: periodEnd
        ? new Date(periodEnd * 1000).toISOString()
        : null,
      cancel_at_period_end: sub.cancel_at_period_end === true,
      updated_at: new Date().toISOString(),
    }, { onConflict: "user_id" });
    if (error) return json({ error: error.message }, 500);

    return json({
      ok: true,
      synced: true,
      status: sub.status,
      current_period_end: periodEnd
        ? new Date(periodEnd * 1000).toISOString()
        : null,
    });
  } catch (error) {
    console.error(error);
    return json({ error: "Synchronisation Stripe impossible." }, 500);
  }
});
