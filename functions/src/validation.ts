import { HttpsError } from "firebase-functions/v2/https";

const MAX_NAME_LENGTH = 100;
const MAX_RELATIONSHIP_LABEL_LENGTH = 40;

export interface CreateFamilySpaceInput {
  spaceName: string;
  recipientName: string;
  relationshipLabel: string;
  fullName: string;
}

function readRequiredText(
  data: Record<string, unknown>,
  key: string,
  maxLength: number,
): string {
  const value = data[key];
  if (typeof value !== "string") {
    throw new HttpsError("invalid-argument", `"${key}" must be a string.`);
  }

  const trimmed = value.trim();
  if (trimmed.length === 0 || trimmed.length > maxLength) {
    throw new HttpsError(
      "invalid-argument",
      `"${key}" must be between 1 and ${maxLength} characters.`,
    );
  }

  if (/[\u0000-\u001F\u007F]/.test(trimmed)) {
    throw new HttpsError(
      "invalid-argument",
      `"${key}" must not contain control characters.`,
    );
  }

  return trimmed;
}

/**
 * Validates the createFamilySpace payload. Only the four declared fields are
 * read; any extra client keys (uid, role, email, ...) are ignored and never
 * stored or logged.
 */
export function parseCreateFamilySpaceInput(data: unknown): CreateFamilySpaceInput {
  if (data === null || typeof data !== "object" || Array.isArray(data)) {
    throw new HttpsError("invalid-argument", "The request payload must be an object.");
  }

  const record = data as Record<string, unknown>;
  return {
    spaceName: readRequiredText(record, "spaceName", MAX_NAME_LENGTH),
    recipientName: readRequiredText(record, "recipientName", MAX_NAME_LENGTH),
    relationshipLabel: readRequiredText(
      record,
      "relationshipLabel",
      MAX_RELATIONSHIP_LABEL_LENGTH,
    ),
    fullName: readRequiredText(record, "fullName", MAX_NAME_LENGTH),
  };
}
