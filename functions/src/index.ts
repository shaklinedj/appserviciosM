import * as functions from "firebase-functions";
import * as admin from "firebase-admin";
import Stripe from "stripe";

admin.initializeApp();
const db = admin.firestore();

// Initialize Stripe
const stripe = new Stripe(functions.config().stripe.secret_key, {
  apiVersion: "2023-10-16",
});

// Payment split configuration
const PLATFORM_PERCENTAGE = 0.15; // 15%
const PROFESSIONAL_PERCENTAGE = 0.85; // 85%

/**
 * Create a Stripe Connect account for a professional
 */
export const createConnectAccount = functions.https.onCall(
  async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError(
        "unauthenticated",
        "User must be authenticated"
      );
    }

    const userId = context.auth.uid;
    const userDoc = await db.collection("users").doc(userId).get();
    const userData = userDoc.data();

    if (!userData || userData.role !== "professional") {
      throw new functions.https.HttpsError(
        "permission-denied",
        "Only professionals can create Connect accounts"
      );
    }

    try {
      const account = await stripe.accounts.create({
        type: "express",
        country: data.country || "US",
        email: data.email,
        capabilities: {
          card_payments: {requested: true},
          transfers: {requested: true},
        },
        business_type: "individual",
      });

      await db.collection("users").doc(userId).update({
        stripeAccountId: account.id,
        stripeAccountStatus: "pending",
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      // Create account link for onboarding
      const accountLink = await stripe.accountLinks.create({
        account: account.id,
        refresh_url: data.refreshUrl,
        return_url: data.returnUrl,
        type: "account_onboarding",
      });

      return {
        accountId: account.id,
        onboardingUrl: accountLink.url,
      };
    } catch (error) {
      console.error("Error creating Connect account:", error);
      throw new functions.https.HttpsError(
        "internal",
        "Failed to create Connect account"
      );
    }
  }
);

/**
 * Process payment for a booking
 */
export const processBookingPayment = functions.https.onCall(
  async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError(
        "unauthenticated",
        "User must be authenticated"
      );
    }

    const {bookingId, paymentMethodId} = data;
    const userId = context.auth.uid;

    try {
      const bookingDoc = await db.collection("bookings").doc(bookingId).get();
      if (!bookingDoc.exists) {
        throw new functions.https.HttpsError(
          "not-found",
          "Booking not found"
        );
      }

      const booking = bookingDoc.data()!;
      if (booking.clientId !== userId) {
        throw new functions.https.HttpsError(
          "permission-denied",
          "Not authorized"
        );
      }

      if (booking.status !== "confirmed") {
        throw new functions.https.HttpsError(
          "failed-precondition",
          "Booking must be confirmed before payment"
        );
      }

      // Get professional's Stripe account
      const professionalDoc = await db
        .collection("users")
        .doc(booking.professionalId)
        .get();
      const professional = professionalDoc.data()!;

      if (!professional.stripeAccountId) {
        throw new functions.https.HttpsError(
          "failed-precondition",
          "Professional hasn't set up payments"
        );
      }

      const amount = Math.round(booking.price * 100); // Convert to cents
      const platformFee = Math.round(amount * PLATFORM_PERCENTAGE);

      // Create payment intent with automatic split
      const paymentIntent = await stripe.paymentIntents.create({
        amount: amount,
        currency: "usd",
        payment_method: paymentMethodId,
        confirm: true,
        automatic_payment_methods: {
          enabled: true,
          allow_redirects: "never",
        },
        application_fee_amount: platformFee,
        transfer_data: {
          destination: professional.stripeAccountId,
        },
        metadata: {
          bookingId: bookingId,
          professionalId: booking.professionalId,
          clientId: userId,
        },
      });

      // Create payment record
      const paymentRef = db.collection("payments").doc();
      await paymentRef.set({
        id: paymentRef.id,
        bookingId: bookingId,
        clientId: userId,
        professionalId: booking.professionalId,
        amount: booking.price,
        platformFee: platformFee / 100,
        professionalAmount: (amount - platformFee) / 100,
        currency: "usd",
        status: "succeeded",
        stripePaymentIntentId: paymentIntent.id,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      // Update booking status
      await bookingDoc.ref.update({
        status: "paid",
        paymentId: paymentRef.id,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      return {
        success: true,
        paymentId: paymentRef.id,
        paymentIntentId: paymentIntent.id,
      };
    } catch (error) {
      console.error("Error processing payment:", error);
      throw new functions.https.HttpsError(
        "internal",
        "Failed to process payment"
      );
    }
  }
);

/**
 * Handle booking status changes
 */
export const onBookingStatusChange = functions.firestore
  .document("bookings/{bookingId}")
  .onUpdate(async (change, context) => {
    const before = change.before.data();
    const after = change.after.data();

    // Status hasn't changed
    if (before.status === after.status) {
      return null;
    }

    const bookingId = context.params.bookingId;

    // Create notification for status change
    await db.collection("notifications").add({
      userId: after.clientId,
      type: "booking_status_changed",
      title: "Booking Status Updated",
      message: `Your booking status changed to ${after.status}`,
      bookingId: bookingId,
      read: false,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    // Notify professional
    await db.collection("notifications").add({
      userId: after.professionalId,
      type: "booking_status_changed",
      title: "Booking Status Updated",
      message: `Booking ${bookingId} status changed to ${after.status}`,
      bookingId: bookingId,
      read: false,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    // If booking is completed, allow review
    if (after.status === "completed") {
      await change.after.ref.update({
        canReview: true,
      });
    }

    return null;
  });

/**
 * Create chat when booking is confirmed
 */
export const onBookingConfirmed = functions.firestore
  .document("bookings/{bookingId}")
  .onCreate(async (snap, context) => {
    const booking = snap.data();
    const bookingId = context.params.bookingId;

    // Create chat for this booking
    const chatRef = db.collection("chats").doc();
    await chatRef.set({
      id: chatRef.id,
      bookingId: bookingId,
      participants: [booking.clientId, booking.professionalId],
      participantInfo: {
        [booking.clientId]: {
          role: "client",
          unreadCount: 0,
        },
        [booking.professionalId]: {
          role: "professional",
          unreadCount: 0,
        },
      },
      lastMessage: null,
      lastMessageAt: null,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    // Update booking with chat reference
    await snap.ref.update({
      chatId: chatRef.id,
    });

    return null;
  });

/**
 * Update chat metadata when new message is sent
 */
export const onMessageCreated = functions.firestore
  .document("chats/{chatId}/messages/{messageId}")
  .onCreate(async (snap, context) => {
    const message = snap.data();
    const chatId = context.params.chatId;

    const chatRef = db.collection("chats").doc(chatId);
    const chatDoc = await chatRef.get();
    const chat = chatDoc.data()!;

    // Update unread counts
    const updates: any = {
      lastMessage: message.text,
      lastMessageAt: message.createdAt,
    };

    // Increment unread count for other participants
    chat.participants.forEach((participantId: string) => {
      if (participantId !== message.senderId) {
        updates[`participantInfo.${participantId}.unreadCount`] =
          admin.firestore.FieldValue.increment(1);
      }
    });

    await chatRef.update(updates);

    // Send notification to other participants
    chat.participants.forEach(async (participantId: string) => {
      if (participantId !== message.senderId) {
        await db.collection("notifications").add({
          userId: participantId,
          type: "new_message",
          title: "New Message",
          message: message.text.substring(0, 50),
          chatId: chatId,
          read: false,
          createdAt: admin.firestore.FieldValue.serverTimestamp(),
        });
      }
    });

    return null;
  });

/**
 * Aggregate platform metrics
 */
export const aggregateMetrics = functions.pubsub
  .schedule("0 0 * * *") // Daily at midnight
  .onRun(async (context) => {
    const today = new Date();
    today.setHours(0, 0, 0, 0);

    // Count active users by role
    const usersSnapshot = await db.collection("users").get();
    const usersByRole: any = {admin: 0, professional: 0, client: 0};

    usersSnapshot.forEach((doc) => {
      const user = doc.data();
      if (user.role in usersByRole) {
        usersByRole[user.role]++;
      }
    });

    // Count bookings by status
    const bookingsSnapshot = await db.collection("bookings").get();
    const bookingsByStatus: any = {};

    bookingsSnapshot.forEach((doc) => {
      const booking = doc.data();
      bookingsByStatus[booking.status] =
        (bookingsByStatus[booking.status] || 0) + 1;
    });

    // Calculate revenue
    const paymentsSnapshot = await db
      .collection("payments")
      .where("createdAt", ">=", today)
      .get();

    let totalRevenue = 0;
    let platformRevenue = 0;
    let professionalRevenue = 0;

    paymentsSnapshot.forEach((doc) => {
      const payment = doc.data();
      totalRevenue += payment.amount;
      platformRevenue += payment.platformFee;
      professionalRevenue += payment.professionalAmount;
    });

    // Store metrics
    await db.collection("metrics").doc(today.toISOString().split("T")[0]).set({
      date: today,
      users: usersByRole,
      bookings: bookingsByStatus,
      revenue: {
        total: totalRevenue,
        platform: platformRevenue,
        professional: professionalRevenue,
      },
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    return null;
  });

/**
 * Handle review creation and update professional rating
 */
export const onReviewCreated = functions.firestore
  .document("reviews/{reviewId}")
  .onCreate(async (snap, context) => {
    const review = snap.data();

    // Update professional's average rating
    const professionalRef = db.collection("users").doc(review.professionalId);
    const professionalDoc = await professionalRef.get();
    const professional = professionalDoc.data()!;

    const currentRating = professional.rating || 0;
    const currentReviewCount = professional.reviewCount || 0;
    const newReviewCount = currentReviewCount + 1;
    const newRating =
      (currentRating * currentReviewCount + review.rating) / newReviewCount;

    await professionalRef.update({
      rating: newRating,
      reviewCount: newReviewCount,
    });

    return null;
  });
