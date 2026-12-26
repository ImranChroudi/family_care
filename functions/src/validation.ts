import { HttpsError } from "firebase-functions/v2/https";

const MAX_NAME_LENGTH = 100;
const MAX_RELATIONSHIP_LABEL_LENGTH = 40;
const MAX_EMAIL_LENGTH = 254;
const MAX_DOCUMENT_ID_LENGTH = 128;
const MAX_TOKEN_LENGTH = 512;
const EMAIL_PATTERN = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const DOCUMENT_ID_PATTERN = /^[A-Za-z0-9_-]+$/;

export type InvitationRole = "caregiver";

export interface CreateFamilySpaceInput {
  spaceName: string;
  recipientName: string;
  relationshipLabel: string;
  fullName: string;
}

export interface CreateInvitationInput {
  spaceId: string;
  email: string;
  role: InvitationRole;
}

export interface AcceptInvitationInput {
  invitationId: string;
  token: string;
}

export interface ConfirmDoseInput {
  spaceId: string;
  doseId: string;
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

function requireObjectPayload(data: unknown): Record<string, unknown> {
  if (data === null || typeof data !== "object" || Array.isArray(data)) {
    throw new HttpsError("invalid-argument", "The request payload must be an object.");
  }
  return data as Record<string, unknown>;
}

function readDocumentId(
  data: Record<string, unknown>,
  key: string,
): string {
  const value = data[key];
  if (typeof value !== "string") {
    throw new HttpsError("invalid-argument", `"${key}" must be a string.`);
  }
  const trimmed = value.trim();
  if (
    trimmed.length < 1 ||
    trimmed.length > MAX_DOCUMENT_ID_LENGTH ||
    !DOCUMENT_ID_PATTERN.test(trimmed)
  ) {
    throw new HttpsError("invalid-argument", `"${key}" is not a valid document id.`);
  }
  return trimmed;
}

/**
 * Validates the createInvitation payload. Only the three declared fields are
 * read; extra client keys (uid, role overrides, ...) are ignored.
 */
export function parseCreateInvitationInput(data: unknown): CreateInvitationInput {
  const record = requireObjectPayload(data);
  const spaceId = readDocumentId(record, "spaceId");

  const emailValue = record.email;
  if (typeof emailValue !== "string") {
    throw new HttpsError("invalid-argument", '"email" must be a string.');
  }
  const email = emailValue.trim().toLowerCase();
  if (
    email.length === 0 ||
    email.length > MAX_EMAIL_LENGTH ||
    !EMAIL_PATTERN.test(email) ||
    /[\u0000-\u001F\u007F]/.test(email)
  ) {
    throw new HttpsError("invalid-argument", '"email" must be a valid email address.');
  }

  const roleValue = record.role;
  if (roleValue !== "caregiver") {
    throw new HttpsError("invalid-argument", '"role" must be "caregiver".');
  }

  return { spaceId, email, role: roleValue };
}

/**
 * Validates the acceptInvitation payload. Only invitationId and token are read.
 */
export function parseAcceptInvitationInput(data: unknown): AcceptInvitationInput {
  const record = requireObjectPayload(data);
  const invitationId = readDocumentId(record, "invitationId");

  const tokenValue = record.token;
  if (typeof tokenValue !== "string") {
    throw new HttpsError("invalid-argument", '"token" must be a string.');
  }
  const token = tokenValue.trim();
  if (
    token.length < 1 ||
    token.length > MAX_TOKEN_LENGTH ||
    /\s/.test(token) ||
    /[\u0000-\u001F\u007F]/.test(token)
  ) {
    throw new HttpsError("invalid-argument", '"token" is not valid.');
  }

  return { invitationId, token };
}

/**
 * Validates the confirmDose payload. Only spaceId and doseId are read.
 */
export function parseConfirmDoseInput(data: unknown): ConfirmDoseInput {
  const record = requireObjectPayload(data);
  return {
    spaceId: readDocumentId(record, "spaceId"),
    doseId: readDocumentId(record, "doseId"),
  };
}
