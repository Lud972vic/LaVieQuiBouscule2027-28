// Résiliation encadrée : possible pendant l'essai ou après commitment_end.
//
// Secrets attendus : STRIPE_SECRET_KEY.
import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { createClient } from "npm:@supabase/supabase-js@2.49.1";
import Stripe from "npm:stripe@17.7.0";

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
    const stripeKey = Deno.env.get("STRIPE_SECRET_KEY");

    if (!stripeKey) {
      return json({ error: "Stripe n'est pas configuré" }, 500);
    }

    const userClient = createClient(supabaseUrl, anonKey, {
      global: { headers: { Authorization: authHeader } },
    });
    const { data: userData, error: userError } = await userClient.auth.getUser();
    if (userError || !userData.user) {
      return json({ error: "Non authentifié" }, 401);
    }

    const admin = createClient(supabaseUrl, serviceKey);
    const { data: subscription } = await admin
      .from("subscriptions")
      .select(
        "stripe_subscription_id, status, trial_end, commitment_end, cancel_at_period_end",
      )
      .eq("user_id", userData.user.id)
      .maybeSingle();

    if (!subscription?.stripe_subscription_id) {
      return json({ error: "Aucun abonnement actif" }, 404);
    }

    if (subscription.cancel_at_period_end) {
      return json({ ok: true, already_scheduled: true });
    }

    const now = new Date();
    const trial = subscription.status === "trialing";
    const commitmentEnd = subscription.commitment_end
      ? new Date(subscription.commitment_end)
      : null;

    if (!trial && commitmentEnd && now < commitmentEnd) {
      return json(
        {
          error:
            "L'engagement de 12 mois est en cours. La résiliation sera "
            + "possible à partir du "
            + commitmentEnd.toLocaleDateString("fr-FR"),
          commitment_end: commitmentEnd.toISOString(),
        },
        403,
      );
    }

    if (!["active", "trialing"].includes(subscription.status)) {
      return json({ error: "Abonnement non résiliable" }, 400);
    }

    const stripe = new Stripe(stripeKey);
    const updated = await stripe.subscriptions.update(
      subscription.stripe_subscription_id,
      { cancel_at_period_end: true },
    );

    return json({
      ok: true,
      cancel_at_period_end: updated.cancel_at_period_end,
      trial_end: updated.trial_end
        ? new Date(updated.trial_end * 1000).toISOString()
        : null,
    });
  } catch (error) {
    console.error(error);
    return json({ error: "Résiliation impossible" }, 500);
  }
});
