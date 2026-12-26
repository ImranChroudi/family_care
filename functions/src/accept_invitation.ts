import { createHash, timingSafeEqual } from "node:crypto";
import { getApps, initializeApp } from "firebase-admin/app";
import {
  FieldValue,
  Timestamp,
  getFirestore,
} from "firebase-admin/firestore";
import { HttpsError, onCall } from "firebase-functions/v2/https";
import { parseAcceptInvitationInput } from "./validation";

export interface AcceptInvitationResult {
  spaceId: string;
}

function hashToken(token: string): string {
  return createHash("sha256").update(token).digest("hex");
}

function hashesMatch(expectedHash: string, providedToken: string): boolean {
  const expected = Buffer.from(expectedHash, "utf8");
  const actual = Buffer.from(hashToken(providedToken), "utf8");
  return expected.length === actual.length && timingSafeEqual(expected, actual);
}

function displayNameFrom(
  existingName: unknown,
  tokenName: unknown,
  email: string,
): string {
  if (typeof existingName === "string" && existingName.trim().length > 0) {
    return existingName.trim().slice(0, 100);
  }
  if (typeof tokenName === "string" && tokenName.trim().length > 0) {
    return tokenName.trim().slice(0, 100);
  }
  return email.slice(0, 100);
}

/**
 * Accepts a pending invitation for the authenticated caller. The caller's
 * verified Auth email must match the invitation email; a matching token hash,
 * pending status, and expiry are also required. Creates the active member and
 * the user's space mirror, marks the invitation accepted, and writes an audit
 * event in one transaction.
 */
export const acceptInvitation = onCall(
  async (request): Promise<AcceptInvitationResult> => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Authentication is required.");
    }

    const uid = request.auth.uid;
    const tokenEmail = request.auth.token.email;
    const emailVerified = request.auth.token.email_verified;
    if (
      typeof tokenEmail !== "string" ||
      tokenEmail.trim().length === 0 ||
      emailVerified !== true
    ) {
      throw new HttpsError(
        "permission-denied",
        "A verified email account is required to accept an invitation.",
      );
    }

    const input = parseAcceptInvitationInput(request.data);

    if (getApps().length === 0) {
      initializeApp();
    }
    const db = getFirestore();

    const secretRef = db.collection("invitationSecrets").doc(input.invitationId);
    const callerEmail = tokenEmail.trim().toLowerCase();
    const callerName = request.auth.token.name;

    return db.runTransaction(async (transaction) => {
      const secretSnap = await transaction.get(secretRef);
      if (!secretSnap.exists) {
        throw new HttpsError("not-found", "Invitation not found.");
      }

      const secret = secretSnap.data();
      const spaceId = secret?.spaceId;
      const secretEmail = secret?.email;
      const tokenHash = secret?.tokenHash;
      if (
        typeof spaceId !== "string" ||
        spaceId.length === 0 ||
        spaceId.includes("/") ||
        typeof secretEmail !== "string" ||
        typeof tokenHash !== "string"
      ) {
        throw new HttpsError("not-found", "Invitation not found.");
      }

      const spaceRef = db.collection("spaces").doc(spaceId);
      const invitationRef = spaceRef
        .collection("invitations")
        .doc(input.invitationId);
      const memberRef = spaceRef.collection("members").doc(uid);
      const userRef = db.collection("users").doc(uid);
      const mirrorsQuery = db.collection(`users/${uid}/spaces`);
      const auditRef = spaceRef.collection("audit").doc();

      const invitationSnap = await transaction.get(invitationRef);
      const spaceSnap = await transaction.get(spaceRef);
      const userSnap = await transaction.get(userRef);
      const mirrorsSnap = await transaction.get(mirrorsQuery);
      const memberSnap = await transaction.get(memberRef);

      if (!invitationSnap.exists || !spaceSnap.exists) {
        throw new HttpsError("not-found", "Invitation not found.");
      }

      const invitation = invitationSnap.data();
      const invitationEmail = invitation?.email;
      const role = invitation?.role;
      const status = invitation?.status;
      const expiresAt = invitation?.expiresAt;

      if (
        typeof invitationEmail !== "string" ||
        secretEmail.toLowerCase() !== invitationEmail.toLowerCase()
      ) {
        throw new HttpsError("not-found", "Invitation not found.");
      }

      if (callerEmail !== invitationEmail.toLowerCase()) {
        throw new HttpsError(
          "permission-denied",
          "Sign in with the email address that was invited.",
        );
      }

      if (status !== "pending") {
        throw new HttpsError(
          "failed-precondition",
          "This invitation is no longer valid.",
        );
      }

      if (
        !(expiresAt instanceof Timestamp) ||
        expiresAt.toMillis() <= Date.now()
      ) {
        throw new HttpsError(
          "failed-precondition",
          "This invitation has expired.",
        );
      }

      if (!hashesMatch(tokenHash, input.token)) {
        throw new HttpsError(
          "failed-precondition",
          "This invitation code is not valid.",
        );
      }

      if (!mirrorsSnap.empty || memberSnap.exists) {
        throw new HttpsError(
          "failed-precondition",
          "This account already belongs to a care space.",
        );
      }

      if (role !== "caregiver") {
        throw new HttpsError(
          "failed-precondition",
          "This invitation role is not supported.",
        );
      }

      const spaceName = spaceSnap.get("name");
      if (typeof spaceName !== "string" || spaceName.trim().length === 0) {
        throw new HttpsError(
          "failed-precondition",
          "The care space is not available.",
        );
      }

      const existingUser = userSnap.data();
      const displayName = displayNameFrom(
        existingUser?.fullName,
        callerName,
        callerEmail,
      );
      const now = FieldValue.serverTimestamp();

      if (!userSnap.exists) {
        transaction.create(userRef, {
          fullName: displayName,
          email: tokenEmail,
          createdAt: now,
          updatedAt: now,
        });
      }

      transaction.create(memberRef, {
        role,
        status: "active",
        displayName,
        joinedAt: now,
      });

      transaction.create(db.collection(`users/${uid}/spaces`).doc(spaceId), {
        spaceId,
        spaceName,
        role,
        joinedAt: now,
      });

      transaction.update(invitationRef, {
        status: "accepted",
        acceptedAt: now,
      });

      transaction.create(auditRef, {
        action: "invitation.accepted",
        actorUid: uid,
        entityType: "invitation",
        entityId: input.invitationId,
        createdAt: now,
      });

      return { spaceId };
    });
  },
);
