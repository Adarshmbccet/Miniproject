const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();

exports.sendMilestoneNotification = functions.firestore
  .document("alerts/{id}")
  .onCreate(async (snap, context) => {

    const data = snap.data();
    const userId = data.userId;

    // 🔥 Get user FCM token
    const userDoc = await admin.firestore()
      .collection("users")
      .doc(userId)
      .get();

    const token = userDoc.data().fcmToken;

    if (!token) {
      console.log("No FCM token found");
      return;
    }

    // 🔔 Send notification
    await admin.messaging().send({
      token: token,
      notification: {
        title: "⚠ Milestone Delay",
        body: `${data.milestone} is delayed. Please check.`,
      },
    });

    console.log("Notification sent!");
  });