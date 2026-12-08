const {createHash} = require("node:crypto");
const {initializeApp} = require("firebase-admin/app");
const {FieldValue, getFirestore} = require("firebase-admin/firestore");
const {getMessaging} = require("firebase-admin/messaging");
const {onCall, HttpsError} = require("firebase-functions/v2/https");
const {onDocumentCreated} = require("firebase-functions/v2/firestore");

initializeApp();

const db = getFirestore();
const messaging = getMessaging();
const region = "us-central1";

function requireUser(request) {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Sign in to continue.");
  }

  return request.auth.uid;
}

function profileSummary(id, data) {
  const name = typeof data.name === "string" ? data.name.trim() : "";
  const username = typeof data.username === "string" ? data.username.trim() : "";
  const initials = name
      .split(/\s+/)
      .filter(Boolean)
      .slice(0, 2)
      .map((part) => part[0].toUpperCase())
      .join("") || "U";

  return {
    id,
    name: name || username || "Creator",
    username,
    initials,
    profession: typeof data.profession === "string" ? data.profession : "Creator",
    category: typeof data.category === "string" ? data.category : "Creative",
    photoUrl: typeof data.photoUrl === "string" ? data.photoUrl : "",
  };
}

exports.getCreators = onCall({region}, async (request) => {
  const userId = requireUser(request);
  const snapshot = await db.collection("users").limit(100).get();

  return {
    creators: snapshot.docs
        .filter((document) => document.id !== userId)
        .map((document) => profileSummary(document.id, document.data())),
  };
});

exports.getFollowing = onCall({region}, async (request) => {
  const userId = requireUser(request);
  const snapshot = await db.collection("users")
      .doc(userId)
      .collection("following")
      .get();
  const profiles = await Promise.all(snapshot.docs.map(async (follow) => {
    const profile = await db.collection("users").doc(follow.id).get();
    return profile.exists ? profileSummary(profile.id, profile.data()) : null;
  }));

  return {creators: profiles.filter(Boolean)};
});

exports.toggleFollow = onCall({region}, async (request) => {
  const followerId = requireUser(request);
  const followedId = request.data?.targetUserId;

  if (typeof followedId !== "string" || followedId.length === 0) {
    throw new HttpsError("invalid-argument", "A target user is required.");
  }
  if (followerId === followedId) {
    throw new HttpsError("failed-precondition", "You cannot follow yourself.");
  }

  const followerRef = db.collection("users").doc(followerId);
  const followedRef = db.collection("users").doc(followedId);
  const followingRef = followerRef.collection("following").doc(followedId);
  const followersRef = followedRef.collection("followers").doc(followerId);

  return db.runTransaction(async (transaction) => {
    const [existingFollow, followedProfile, followerProfile] = await Promise.all([
      transaction.get(followingRef),
      transaction.get(followedRef),
      transaction.get(followerRef),
    ]);

    if (!followedProfile.exists || !followerProfile.exists) {
      throw new HttpsError("not-found", "The requested profile was not found.");
    }

    if (existingFollow.exists) {
      transaction.delete(followingRef);
      transaction.delete(followersRef);
      transaction.update(followerRef, {
        followingCount: FieldValue.increment(-1),
      });
      transaction.update(followedRef, {
        followersCount: FieldValue.increment(-1),
      });

      return {isFollowing: false};
    }

    const actor = profileSummary(followerId, followerProfile.data());
    const notificationRef = followedRef.collection("notifications").doc();

    transaction.set(followingRef, {
      userId: followedId,
      createdAt: FieldValue.serverTimestamp(),
    });
    transaction.set(followersRef, {
      userId: followerId,
      createdAt: FieldValue.serverTimestamp(),
    });
    transaction.update(followerRef, {
      followingCount: FieldValue.increment(1),
    });
    transaction.update(followedRef, {
      followersCount: FieldValue.increment(1),
    });
    transaction.set(notificationRef, {
      actorId: actor.id,
      actorName: actor.name,
      actorInitials: actor.initials,
      type: "follow",
      message: "started following you.",
      createdAt: FieldValue.serverTimestamp(),
      isRead: false,
    });

    return {isFollowing: true};
  });
});

exports.registerPushToken = onCall({region}, async (request) => {
  const userId = requireUser(request);
  const token = request.data?.token;

  if (typeof token !== "string" || token.length < 20 || token.length > 4096) {
    throw new HttpsError("invalid-argument", "A valid push token is required.");
  }

  const tokenId = createHash("sha256").update(token).digest("hex");
  const oldRegistrations = await db.collectionGroup("pushTokens")
      .where("token", "==", token)
      .get();
  const batch = db.batch();

  for (const registration of oldRegistrations.docs) {
    if (registration.ref.path !==
        `users/${userId}/pushTokens/${tokenId}`) {
      batch.delete(registration.ref);
    }
  }
  batch.set(
      db.collection("users")
          .doc(userId)
          .collection("pushTokens")
          .doc(tokenId),
      {token, updatedAt: FieldValue.serverTimestamp()},
  );
  await batch.commit();

  return {registered: true};
});

exports.unregisterPushToken = onCall({region}, async (request) => {
  const userId = requireUser(request);
  const token = request.data?.token;

  if (typeof token !== "string" || token.length < 20 || token.length > 4096) {
    throw new HttpsError("invalid-argument", "A valid push token is required.");
  }

  const tokenId = createHash("sha256").update(token).digest("hex");
  await db.collection("users")
      .doc(userId)
      .collection("pushTokens")
      .doc(tokenId)
      .delete();

  return {unregistered: true};
});

exports.notifyFollowersOfStory = onDocumentCreated(
    {document: "stories/{storyId}", region},
    async (event) => {
      const story = event.data?.data();
      const ownerId = story?.userId;
      const actorName = story?.userName;

      if (typeof ownerId !== "string" || typeof actorName !== "string") {
        throw new Error("Story is missing its creator identity.");
      }

      const followers = await db.collection("users")
          .doc(ownerId)
          .collection("followers")
          .get();

      for (let offset = 0; offset < followers.docs.length; offset += 450) {
        const batch = db.batch();
        const page = followers.docs.slice(offset, offset + 450);

        for (const follower of page) {
          if (follower.id === ownerId) continue;

          const notificationRef = db.collection("users")
              .doc(follower.id)
              .collection("notifications")
              .doc(event.id);

          batch.set(notificationRef, {
            actorId: ownerId,
            actorName,
            actorInitials: actorName
                .trim()
                .split(/\s+/)
                .filter(Boolean)
                .slice(0, 2)
                .map((part) => part[0].toUpperCase())
                .join("") || "U",
            type: "story",
            message: "posted a new story.",
            storyId: event.params.storyId,
            createdAt: FieldValue.serverTimestamp(),
            isRead: false,
          });
        }

        await batch.commit();
      }
    },
);

exports.sendNotificationPush = onDocumentCreated(
    {document: "users/{userId}/notifications/{notificationId}", region},
    async (event) => {
      const notification = event.data?.data();
      if (!notification || !["follow", "story"].includes(notification.type)) {
        return;
      }
      if (
        typeof notification.actorName !== "string" ||
        notification.actorName.trim().length === 0 ||
        typeof notification.message !== "string"
      ) {
        throw new Error("Notification is missing its actor or message.");
      }

      const tokensSnapshot = await db.collection("users")
          .doc(event.params.userId)
          .collection("pushTokens")
          .get();
      const tokens = tokensSnapshot.docs
          .map((document) => ({document, token: document.get("token")}))
          .filter((entry) => typeof entry.token === "string");

      for (let offset = 0; offset < tokens.length; offset += 500) {
        const page = tokens.slice(offset, offset + 500);
        const result = await messaging.sendEachForMulticast({
          tokens: page.map((entry) => entry.token),
          notification: {
            title: notification.type === "follow" ? "New follower" : "New story",
            body: `${notification.actorName} ${notification.message}`,
          },
          data: {
            notificationId: event.params.notificationId,
            type: notification.type,
          },
          android: {priority: "high"},
          apns: {payload: {aps: {sound: "default"}}},
        });

        const invalidTokens = [];
        result.responses.forEach((response, index) => {
          const code = response.error?.code;
          if (
            code === "messaging/registration-token-not-registered" ||
            code === "messaging/invalid-registration-token"
          ) {
            invalidTokens.push(page[index].document.ref.delete());
          }
        });

        await Promise.all(invalidTokens);
      }
    },
);
