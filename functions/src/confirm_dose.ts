import { getApps, initializeApp } from "firebase-admin/app";
import { FieldValue, getFirestore } from "firebase-admin/firestore";
import { HttpsError, onCall } from "firebase-functions/v2/https";
import { parseConfirmDoseInput } from "./validation";

export interface ConfirmDoseResult {
  doseId: string;
  status: "taken";
}

function isNonEmptyDocumentId(value: unknown): value is string {
  return typeof value === "string" && value.length > 0 && !value.includes("/");
}

function isStringList(value: unknown): value is string[] {
  return (
    Array.isArray(value) &&
    value.every((item) => typeof item === "string" && item.length > 0)
  );
}

/**
 * Confirms one pending dose through a transaction. Only an active admin, an
 * assigned active caregiver (from the dose's caregiverUids snapshot), or the
 * recipient's linked active account may confirm. A dose is confirmed once;
 * server time and the caller uid are stored, and no medical details are logged
 * or written to the audit event.
 */
export const confirmDose = onCall(
  async (request): Promise<ConfirmDoseResult> => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Authentication is required.");
    }

    const uid = request.auth.uid;
    const input = parseConfirmDoseInput(request.data);

    if (getApps().length === 0) {
      initializeApp();
    }
    const db = getFirestore();

    const spaceRef = db.collection("spaces").doc(input.spaceId);
    const memberRef = spaceRef.collection("members").doc(uid);
    const doseRef = spaceRef.collection("doses").doc(input.doseId);
    const auditRef = spaceRef.collection("audit").doc();

    return db.runTransaction(async (transaction) => {
      const memberSnap = await transaction.get(memberRef);
      if (!memberSnap.exists) {
        throw new HttpsError(
          "permission-denied",
          "You are not allowed to confirm this dose.",
        );
      }

      const member = memberSnap.data();
      const role = member?.role;
      if (
        member?.status !== "active" ||
        (role !== "admin" &&
          role !== "caregiver" &&
          role !== "care_recipient")
      ) {
        throw new HttpsError(
          "permission-denied",
          "You are not allowed to confirm this dose.",
        );
      }

      const doseSnap = await transaction.get(doseRef);
      if (!doseSnap.exists) {
        throw new HttpsError("not-found", "Dose not found.");
      }

      const dose = doseSnap.data();
      const medicationId = dose?.medicationId;
      const scheduleId = dose?.scheduleId;
      const recipientId = dose?.recipientId;
      const caregiverUids = dose?.caregiverUids;
      const status = dose?.status;
      if (
        !isNonEmptyDocumentId(medicationId) ||
        !isNonEmptyDocumentId(scheduleId) ||
        !isNonEmptyDocumentId(recipientId) ||
        !isStringList(caregiverUids) ||
        typeof status !== "string"
      ) {
        throw new HttpsError(
          "failed-precondition",
          "This dose cannot be confirmed.",
        );
      }

      let authorized =
        role === "admin" ||
        (role === "caregiver" && caregiverUids.includes(uid));

      if (!authorized) {
        const recipientRef = spaceRef
          .collection("recipients")
          .doc(recipientId);
        const recipientSnap = await transaction.get(recipientRef);
        const linkedUid = recipientSnap.exists
          ? recipientSnap.get("linkedUid")
          : undefined;
        authorized = typeof linkedUid === "string" && linkedUid === uid;
      }

      if (!authorized) {
        throw new HttpsError(
          "permission-denied",
          "You are not allowed to confirm this dose.",
        );
      }

      if (status !== "pending") {
        throw new HttpsError(
          "failed-precondition",
          "This dose is no longer pending.",
        );
      }

      const now = FieldValue.serverTimestamp();
      transaction.update(doseRef, {
        status: "taken",
        confirmedByUid: uid,
        confirmedAt: now,
      });
      transaction.create(auditRef, {
        action: "dose.confirmed",
        actorUid: uid,
        entityType: "dose",
        entityId: input.doseId,
        createdAt: now,
      });

      return { doseId: input.doseId, status: "taken" as const };
    });
  },
);
