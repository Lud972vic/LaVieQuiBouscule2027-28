// Ouvre le portail client Stripe (gestion de l'abonnement).
//
// Secrets attendus : STRIPE_SECRET_KEY, APP_URL.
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
    const appUrl = Deno.env.get("APP_URL") ?? "http://127.0.0.1:8092";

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
    const { data: mapping } = await admin
      .from("stripe_customers")
      .select("customer_id")
      .eq("user_id", userData.user.id)
      .maybeSingle();

    if (!mapping?.customer_id) {
      return json({ error: "Aucun client Stripe" }, 404);
    }

    const stripe = new Stripe(stripeKey);
    const baseUrl = appUrl.replace(/\/$/, "");
    const configuration = Deno.env.get("STRIPE_PORTAL_CONFIGURATION_ID");
    const session = await stripe.billingPortal.sessions.create({
      customer: mapping.customer_id,
      return_url: `${baseUrl}/#/premium`,
      ...(configuration ? { configuration } : {}),
    });

    return json({ url: session.url });
  } catch (error) {
    console.error(error);
    return json({ error: "Impossible d'ouvrir le portail Stripe" }, 500);
  }
});
