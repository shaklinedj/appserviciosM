import * as admin from "firebase-admin";
import * as functions from "firebase-functions";
import Stripe from "stripe";

admin.initializeApp();

const stripeSecret =
  functions.config().stripe?.secret || process.env.STRIPE_SECRET || "";
const stripe = stripeSecret
  ? new Stripe(stripeSecret, {
      apiVersion: "2024-06-20",
    })
  : null;
const allowedStripeHostsRaw =
  functions.config().stripe?.allowed_hosts || process.env.ALLOWED_HOSTS;
const allowedStripeHosts = allowedStripeHostsRaw
  ? allowedStripeHostsRaw.split(",")
  : [];
const PROFESSIONAL_SHARE = 0.85;
const PLATFORM_COMMISSION = 0.15;
const messages = {
  stripeNotConfigured: "Stripe no está configurado.",
  authRequired: "Autenticación requerida.",
  roleDenied: "Solo admins o profesionales pueden crear enlaces de onboarding.",
  accountIdRequired: "accountId requerido",
  invalidUrl:
    "refreshUrl y returnUrl deben ser https y pertenecer al dominio permitido.",
};

const isAllowedUrl = (url?: string) => {
  if (!url) return false;
  try {
    const parsed = new URL(url);
    const https = parsed.protocol === "https:";
    if (!https) return false;
    if (allowedStripeHosts.length === 0) return true;
    return allowedStripeHosts.includes(parsed.host);
  } catch (error) {
    console.warn("URL validation error", error);
    return false;
  }
};

export const onServiceCompleted = functions.firestore
  .document("services/{serviceId}")
  .onUpdate(async (change, context) => {
    const before = change.before.data();
    const after = change.after.data();
    if (!before || !after) {
      return;
    }

    if (before.status === "completed" || after.status !== "completed") {
      return;
    }

    const rawTotalCents = after.totalCents;
    if (rawTotalCents == null) {
      console.warn(
        `Missing totalCents for service ${context.params.serviceId}. Ensure services/{serviceId}.totalCents is set before completion.`
      );
      return;
    }

    const totalCents: number = Math.round(Number(rawTotalCents));
    if (Number.isNaN(totalCents) || totalCents < 0) {
      console.warn(
        `Invalid totalCents (${rawTotalCents}) for service ${context.params.serviceId}. Amount must be zero or positive integer.`
      );
      return;
    }

    const professionalCut = Math.round(totalCents * PROFESSIONAL_SHARE);
    const platformFee = totalCents - professionalCut;
    const currency = (after.currency as string | undefined)?.toLowerCase() || "usd";
    const connectAccountId = after.connectAccountId as string | undefined;

    if (stripe && connectAccountId) {
      try {
        await stripe.transfers.create({
          amount: professionalCut,
          currency,
          destination: connectAccountId,
          description: `Servicio ${context.params.serviceId}`,
        });
      } catch (error) {
        console.error(
          "Stripe transfer failed",
          context.params.serviceId,
          connectAccountId,
          error
        );
        throw new functions.https.HttpsError(
          "internal",
          "No se pudo completar la transferencia a Stripe Connect."
        );
      }
    } else {
      console.warn("Stripe not configured or missing connect account", {
        stripeConfigured: Boolean(stripe),
        connectAccountId,
      });
      return;
    }

    const settlementPayload = {
      professionalCut,
      platformFee,
      currency,
      professionalId: after.professionalId,
      clientId: after.clientId,
      payoutAccount: connectAccountId,
      status: "scheduled_transfer",
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    };

    await admin.firestore()
      .collection("finances")
      .doc(context.params.serviceId)
      .set(settlementPayload, { merge: true });

    await change.after.ref
      .collection("settlement")
      .doc("latest")
      .set(settlementPayload, { merge: true });
  });

export const createAccountLink = functions.https.onCall(async (data, context) => {
  if (!stripe) {
    throw new functions.https.HttpsError(
      "failed-precondition",
      messages.stripeNotConfigured
    );
  }

  if (!context.auth) {
    throw new functions.https.HttpsError(
      "unauthenticated",
      messages.authRequired
    );
  }

  const userRole = context.auth.token.role as string | undefined;
  if (userRole !== "professional" && userRole !== "admin") {
    throw new functions.https.HttpsError(
      "permission-denied",
      messages.roleDenied
    );
  }

  const accountId = data.accountId as string | undefined;
  if (!accountId) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      messages.accountIdRequired
    );
  }

  if (!isAllowedUrl(data.refreshUrl) || !isAllowedUrl(data.returnUrl)) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      messages.invalidUrl
    );
  }

  const link = await stripe.accountLinks.create({
    account: accountId,
    refresh_url: data.refreshUrl,
    return_url: data.returnUrl,
    type: "account_onboarding",
  });

  return { url: link.url };
});
