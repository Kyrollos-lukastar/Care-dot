const functions = require("firebase-functions");
const admin = require("firebase-admin");
const Stripe = require("stripe");
admin.initializeApp();

// Set your stripe secret via:
// firebase functions:config:set stripe.secret="sk_test_..."
const stripe = Stripe(functions.config().stripe.secret);

exports.createCheckoutSession = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
  }

  const { priceId, successUrl, cancelUrl, consultationId } = data;

  try {
    const session = await stripe.checkout.sessions.create({
      mode: "payment",
      payment_method_types: ["card"],
      line_items: [
        {
          price: priceId,
          quantity: 1,
        },
      ],
      success_url: successUrl,
      cancel_url: cancelUrl,
      metadata: {
        consultationId: consultationId || '',
        userId: context.auth.uid
      }
    });

    const paymentRef = admin.firestore().collection('payments').doc();
    await paymentRef.set({
      userId: context.auth.uid,
      consultationId: consultationId || null,
      checkoutUrl: session.url,
      sessionId: session.id,
      status: 'created',
      createdAt: admin.firestore.FieldValue.serverTimestamp()
    });

    return { url: session.url };
  } catch (error) {
    console.error(error);
    throw new functions.https.HttpsError('internal', error.message);
  }
});
