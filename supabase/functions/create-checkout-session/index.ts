// Crée une session Stripe Checkout pour l'utilisateur connecté.
//
// Secrets attendus (supabase/functions/.env, jamais versionné) :
// STRIPE_SECRET_KEY, STRIPE_PRICE_ID, APP_URL.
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
    const priceId = Deno.env.get("STRIPE_PRICE_ID");
    const appUrl = Deno.env.get("APP_URL") ?? "http://127.0.0.1:8092";

    if (!stripeKey || !priceId) {
      return json({ error: "Stripe n'est pas configuré" }, 500);
    }

    const userClient = createClient(supabaseUrl, anonKey, {
      global: { headers: { Authorization: authHeader } },
    });
    const { data: userData, error: userError } = await userClient.auth.getUser();
    if (userError || !userData.user) {
      return json({ error: "Non authentifié" }, 401);
    }
    const user = userData.user;
    const admin = createClient(supabaseUrl, serviceKey);
    const stripe = new Stripe(stripeKey);

    let customerId: string | null = null;
    const { data: mapping } = await admin
      .from("stripe_customers")
      .select("customer_id")
      .eq("user_id", user.id)
      .maybeSingle();
    customerId = mapping?.customer_id ?? null;

    if (!customerId) {
      const customer = await stripe.customers.create({
        email: user.email ?? undefined,
        metadata: { user_id: user.id },
      });
      customerId = customer.id;
      await admin.from("stripe_customers").insert({
        user_id: user.id,
        customer_id: customerId,
      });
    }

    const commitmentMonths = Number(Deno.env.get("COMMITMENT_MONTHS") ?? "12");
    const trialDays = Number(Deno.env.get("TRIAL_DAYS") ?? "15");
    const baseUrl = appUrl.replace(/\/$/, "");
    const session = await stripe.checkout.sessions.create({
      mode: "subscription",
      customer: customerId,
      line_items: [{ price: priceId, quantity: 1 }],
      // Flutter web utilise le routage par fragment : /#/premium.
      success_url: `${baseUrl}/#/premium?success=1`,
      cancel_url: `${baseUrl}/#/premium?canceled=1`,
      client_reference_id: user.id,
      allow_promotion_codes: true,
      metadata: { user_id: user.id },
      subscription_data: {
        ...(trialDays > 0 ? { trial_period_days: trialDays } : {}),
        metadata: {
          user_id: user.id,
          commitment_months: String(commitmentMonths),
          trial_days: String(trialDays),
        },
      },
    });

    return json({ url: session.url });
  } catch (error) {
    console.error(error);
    return json({ error: "Impossible de créer la session Stripe" }, 500);
  }
});
