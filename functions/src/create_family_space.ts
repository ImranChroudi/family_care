import { getApps, initializeApp } from "firebase-admin/app";
import { FieldValue, getFirestore } from "firebase-admin/firestore";
import { HttpsError, onCall } from "firebase-functions/v2/https";
import { parseCreateFamilySpaceInput } from "./validation";

const DEFAULT_TIME_ZONE = "Africa/Casablanca";

export interface CreateFamilySpaceResult {
  spaceId: string;
  recipientId: string;
}

/**
 * Creates a family space bootstrap for the authenticated caller in a single
 * transaction: user profile (if missing), space, admin membership, care
 * recipient, "my space" mirror, and an audit event. Refuses a user who
 * already has a space. Identity and email come only from the verified token.
 */
export const createFamilySpace = onCall(
  async (request): Promise<CreateFamilySpaceResult> => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Authentication is required.");
    }

    const uid = request.auth.uid;
    const email = request.auth.token.email;
    if (typeof email !== "string" || email.trim().length === 0) {
      throw new HttpsError(
        "failed-precondition",
        "The signed-in account must have an email address.",
      );
    }

    const input = parseCreateFamilySpaceInput(request.data);

    if (getApps().length === 0) {
      initializeApp();
    }
    const db = getFirestore();

    const userRef = db.doc(`users/${uid}`);
    const spaceRef = db.collection("spaces").doc();
    const memberRef = spaceRef.collection("members").doc(uid);
    const recipientRef = spaceRef.collection("recipients").doc();
    const mirrorRef = db.doc(`users/${uid}/spaces/${spaceRef.id}`);
    const auditRef = spaceRef.collection("audit").doc();
    const mirrorsQuery = db.collection(`users/${uid}/spaces`);

    return db.runTransaction(async (transaction) => {
      // Read both before any write. Touching users/{uid} on every call also
      // serializes concurrent calls for the same user: the second transaction
      // conflicts and retries, then sees the mirror created by the first.
      const userSnap = await transaction.get(userRef);
      const mirrorsSnap = await transaction.get(mirrorsQuery);

      if (!mirrorsSnap.empty) {
        throw new HttpsError(
          "failed-precondition",
          "A care space already exists for this user.",
        );
      }

      const now = FieldValue.serverTimestamp();
      const existingFullName = userSnap.exists
        ? (userSnap.get("fullName") as string)
        : input.fullName;

      if (userSnap.exists) {
        transaction.update(userRef, { updatedAt: now });
      } else {
        transaction.create(userRef, {
          fullName: input.fullName,
          email,
          createdAt: now,
          updatedAt: now,
        });
      }

      transaction.create(spaceRef, {
        name: input.spaceName,
        createdByUid: uid,
        createdAt: now,
        updatedAt: now,
      });

      transaction.create(memberRef, {
        role: "admin",
        status: "active",
        displayName: existingFullName,
        joinedAt: now,
      });

      transaction.create(recipientRef, {
        fullName: input.recipientName,
        timeZone: DEFAULT_TIME_ZONE,
        relationships: { [uid]: input.relationshipLabel },
        createdAt: now,
        updatedAt: now,
      });

      transaction.create(mirrorRef, {
        spaceId: spaceRef.id,
        spaceName: input.spaceName,
        role: "admin",
        joinedAt: now,
      });

      transaction.create(auditRef, {
        action: "space.created",
        actorUid: uid,
        entityType: "space",
        entityId: spaceRef.id,
        createdAt: now,
      });

      return { spaceId: spaceRef.id, recipientId: recipientRef.id };
    });
  },
);
