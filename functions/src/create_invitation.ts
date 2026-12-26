import { createHash, randomBytes } from "node:crypto";
import { getApps, initializeApp } from "firebase-admin/app";
import {
  FieldValue,
  Timestamp,
  getFirestore,
} from "firebase-admin/firestore";
import { logger } from "firebase-functions/logger";
import { HttpsError, onCall } from "firebase-functions/v2/https";
import { parseCreateInvitationInput } from "./validation";

const INVITATION_TTL_MS = 7 * 24 * 60 * 60 * 1000;
const DEFAULT_INVITE_LINK_BASE_URL = "http://127.0.0.1:7357";

export interface CreateInvitationResult {
  invitationId: string;
}

function hashToken(token: string): string {
  return createHash("sha256").update(token).digest("hex");
}

function isEmulator(): boolean {
  return process.env.FUNCTIONS_EMULATOR === "true";
}

function buildInvitationLink(invitationId: string, token: string): string {
  const configuredBase =
    process.env.INVITE_LINK_BASE_URL ?? DEFAULT_INVITE_LINK_BASE_URL;
  const base = configuredBase.replace(/\/+$/, "");
  const query =
    `invitationId=${encodeURIComponent(invitationId)}` +
    `&token=${encodeURIComponent(token)}`;
  return `${base}/#/accept-invitation?${query}`;
}

/**
 * Creates a pending invitation and its secret token hash. Only an active admin
 * of the space may invite; only caregivers can be invited in v1. Locally no
 * email is sent: the link is printed to the Functions emulator log instead.
 */
export const createInvitation = onCall(
  async (request): Promise<CreateInvitationResult> => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Authentication is required.");
    }

    const uid = request.auth.uid;
    const input = parseCreateInvitationInput(request.data);

    if (!isEmulator()) {
      throw new HttpsError(
        "failed-precondition",
        "Invitation email delivery is not configured.",
      );
    }

    if (getApps().length === 0) {
      initializeApp();
    }
    const db = getFirestore();

    const spaceRef = db.collection("spaces").doc(input.spaceId);
    const memberRef = spaceRef.collection("members").doc(uid);
    const invitationsQuery = spaceRef
      .collection("invitations")
      .where("email", "==", input.email)
      .where("status", "==", "pending");
    const invitationRef = spaceRef.collection("invitations").doc();
    const secretRef = db.collection("invitationSecrets").doc(invitationRef.id);
    const auditRef = spaceRef.collection("audit").doc();

    const token = randomBytes(32).toString("base64url");
    const tokenHash = hashToken(token);
    const expiresAt = Timestamp.fromMillis(Date.now() + INVITATION_TTL_MS);

    await db.runTransaction(async (transaction) => {
      const memberSnap = await transaction.get(memberRef);
      if (!memberSnap.exists) {
        throw new HttpsError(
          "permission-denied",
          "Only a space admin can invite family members.",
        );
      }
      const member = memberSnap.data();
      if (
        member?.status !== "active" ||
        member.role !== "admin"
      ) {
        throw new HttpsError(
          "permission-denied",
          "Only a space admin can invite family members.",
        );
      }

      const pendingSnap = await transaction.get(invitationsQuery);
      if (!pendingSnap.empty) {
        throw new HttpsError(
          "already-exists",
          "A pending invitation already exists for this email address.",
        );
      }

      const now = FieldValue.serverTimestamp();

      transaction.create(invitationRef, {
        email: input.email,
        role: input.role,
        status: "pending",
        invitedByUid: uid,
        expiresAt,
        createdAt: now,
      });

      transaction.create(secretRef, {
        spaceId: input.spaceId,
        email: input.email,
        tokenHash,
      });

      transaction.create(auditRef, {
        action: "invitation.created",
        actorUid: uid,
        entityType: "invitation",
        entityId: invitationRef.id,
        createdAt: now,
      });
    });

    // Local development only: never log invitation tokens in production.
    logger.info(
      `Invitation link (local emulator only): ${buildInvitationLink(
        invitationRef.id,
        token,
      )}`,
    );

    return { invitationId: invitationRef.id };
  },
);
