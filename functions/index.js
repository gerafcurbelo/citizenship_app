// functions/index.js
const functions = require("firebase-functions/v1");  // 👈 v1 explícito
const admin = require("firebase-admin");

admin.initializeApp();

exports.createNewUserDocument = functions.auth.user().onCreate((user) => {
  const { uid, email, displayName } = user;

  return admin.firestore().collection("users").doc(uid).set({
    email: email || null,
    displayName: displayName || null,
    userType: "standard",
    civicProgress: 0,
    n400Progress: 0,
    medals: [],
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });
});
