// Reçoit les événements Stripe et met à jour la table subscriptions.
//
// Secrets attendus : STRIPE_SECRET_KEY, STRIPE_WEBHOOK_SECRET.
import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { createClient } from "npm:@supabase/supabase-js@2.49.1";
import Stripe from "npm:stripe@17.7.0";

const cors = {
  "Access-Control-Allow-Origin": Deno.env.get("APP_ORIGIN") ?? "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type, stripe-signature",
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

  const stripeKey = Deno.env.get("STRIPE_SECRET_KEY");
  const webhookSecret = Deno.env.get("STRIPE_WEBHOOK_SECRET");
  const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;

  if (!stripeKey || !webhookSecret) {
    return json({ error: "Stripe n'est pas configuré" }, 500);
  }

  const stripe = new Stripe(stripeKey);
  const admin = createClient(supabaseUrl, serviceKey);
  const signature = req.headers.get("stripe-signature");
  const body = await req.text();

  let event: any;
  try {
    event = await stripe.webhooks.constructEventAsync(
      body,
      signature ?? "",
      webhookSecret,
    );
  } catch (error) {
    console.error("Signature Stripe invalide", error);
    return json({ error: "Signature invalide" }, 400);
  }

  async function findUserId(subscription: any): Promise<string | null> {
    if (subscription.metadata?.user_id) return subscription.metadata.user_id;
    const { data } = await admin
      .from("stripe_customers")
      .select("user_id")
      .eq("customer_id", subscription.customer)
      .maybeSingle();
    return data?.user_id ?? null;
  }

  async function upsertSubscription(subscription: any) {
    const userId = await findUserId(subscription);
    if (!userId) {
      console.warn("Aucun utilisateur pour l'abonnement", subscription.id);
      return;
    }

    const months = Number(subscription.metadata?.commitment_months ?? "12");
    // L'engagement commence à la fin de l'essai, pas à la création.
    const commitmentStart = subscription.trial_end
      ? new Date(subscription.trial_end * 1000)
      : subscription.created
      ? new Date(subscription.created * 1000)
      : new Date();
    const commitmentEnd = new Date(commitmentStart);
    commitmentEnd.setMonth(commitmentEnd.getMonth() + months);

    await admin.from("subscriptions").upsert(
      {
        user_id: userId,
        stripe_customer_id: subscription.customer,
        stripe_subscription_id: subscription.id,
        plan: "premium",
        status: subscription.status,
        price_id: subscription.items?.data?.[0]?.price?.id ?? null,
        trial_end: subscription.trial_end
          ? new Date(subscription.trial_end * 1000).toISOString()
          : null,
        current_period_start: subscription.current_period_start
          ? new Date(subscription.current_period_start * 1000).toISOString()
          : null,
        current_period_end: subscription.current_period_end
          ? new Date(subscription.current_period_end * 1000).toISOString()
          : null,
        commitment_start: commitmentStart.toISOString(),
        commitment_end: commitmentEnd.toISOString(),
        cancel_at_period_end: subscription.cancel_at_period_end ?? false,
        updated_at: new Date().toISOString(),
      },
      { onConflict: "user_id" },
    );
  }

  try {
    switch (event.type) {
      case "checkout.session.completed": {
        const session = event.data.object;
        if (session.subscription) {
          const subscription = await stripe.subscriptions.retrieve(
            session.subscription as string,
          );
          await upsertSubscription(subscription);
        }
        break;
      }
      case "customer.subscription.created":
      case "customer.subscription.updated":
      case "customer.subscription.deleted": {
        await upsertSubscription(event.data.object);
        break;
      }
      case "invoice.payment_failed": {
        const invoice = event.data.object;
        if (invoice.subscription) {
          const subscription = await stripe.subscriptions.retrieve(
            invoice.subscription as string,
          );
          await upsertSubscription(subscription);
        }
        break;
      }
      default:
        break;
    }
    return json({ received: true });
  } catch (error) {
    console.error("Traitement webhook impossible", error);
    return json({ error: "Traitement impossible" }, 500);
  }
});
