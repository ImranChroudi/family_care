import { initializeApp, getApps } from "firebase-admin/app";
import { getAuth } from "firebase-admin/auth";
import { getFirestore } from "firebase-admin/firestore";

export const PROJECT_ID = "demo-familycare";
export const REGION = "us-central1";
export const AUTH_EMULATOR = "http://127.0.0.1:9099";
export const FIRESTORE_EMULATOR = "http://127.0.0.1:8080";
export const FUNCTIONS_EMULATOR = "http://127.0.0.1:5001";
export const PASSWORD = "TestPassword123!";

process.env.FIRESTORE_EMULATOR_HOST ??= "127.0.0.1:8080";
process.env.FIREBASE_AUTH_EMULATOR_HOST ??= "127.0.0.1:9099";
process.env.GCLOUD_PROJECT ??= PROJECT_ID;

if (getApps().length === 0) {
  initializeApp({ projectId: PROJECT_ID });
}

export const db = getFirestore();
export const auth = getAuth();

export async function clearAll() {
  await fetch(
    `${FIRESTORE_EMULATOR}/emulator/v1/projects/${PROJECT_ID}/databases/(default)/documents`,
    { method: "DELETE" },
  );
  await fetch(`${AUTH_EMULATOR}/emulator/v1/projects/${PROJECT_ID}/accounts`, {
    method: "DELETE",
  });
}

export async function createUserAndToken({
  uid,
  email,
  emailVerified = true,
}) {
  await auth.createUser({
    uid,
    email,
    emailVerified,
    password: PASSWORD,
  });
  return signInWithPassword(email);
}

export async function signInWithPassword(email) {
  const res = await fetch(
    `${AUTH_EMULATOR}/identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=fake-api-key`,
    {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ email, password: PASSWORD, returnSecureToken: true }),
    },
  );
  const body = await res.json();
  if (!body.idToken) {
    throw new Error(`Auth emulator sign-in failed: ${JSON.stringify(body)}`);
  }
  return body.idToken;
}

export async function createUserTokenWithoutEmail(uid) {
  await auth.createUser({ uid });
  const customToken = await auth.createCustomToken(uid);
  const res = await fetch(
    `${AUTH_EMULATOR}/identitytoolkit.googleapis.com/v1/accounts:signInWithCustomToken?key=fake-api-key`,
    {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ token: customToken, returnSecureToken: true }),
    },
  );
  const body = await res.json();
  if (!body.idToken) {
    throw new Error(`Auth emulator custom sign-in failed: ${JSON.stringify(body)}`);
  }
  return body.idToken;
}

export async function callFunction(name, data, token) {
  const headers = { "Content-Type": "application/json" };
  if (token) {
    headers.Authorization = `Bearer ${token}`;
  }
  const res = await fetch(
    `${FUNCTIONS_EMULATOR}/${PROJECT_ID}/${REGION}/${name}`,
    {
      method: "POST",
      headers,
      body: JSON.stringify({ data }),
    },
  );
  const text = await res.text();
  let body;
  try {
    body = JSON.parse(text);
  } catch {
    body = { raw: text };
  }
  return { httpStatus: res.status, body };
}

export async function callScheduledFunction(name, { scheduleTime } = {}) {
  const headers = { "Content-Type": "application/json" };
  if (scheduleTime) {
    headers["X-CloudScheduler-ScheduleTime"] = scheduleTime;
  }
  const res = await fetch(
    `${FUNCTIONS_EMULATOR}/${PROJECT_ID}/${REGION}/${name}-0`,
    {
      method: "POST",
      headers,
      body: "{}",
    },
  );
  const text = await res.text();
  let body;
  try {
    body = JSON.parse(text);
  } catch {
    body = { raw: text };
  }
  return { httpStatus: res.status, body };
}

export function resultOf(response) {
  if (response.body && typeof response.body === "object" && "result" in response.body) {
    return response.body.result;
  }
  return response.body;
}

export function errorOf(response) {
  return response.body?.error ?? null;
}

export async function waitForFunctions(token) {
  const deadline = Date.now() + 30000;
  let lastError = null;
  while (Date.now() < deadline) {
    try {
      const res = await callFunction("ping", {}, token);
      if (res.httpStatus === 200) {
        return;
      }
      lastError = new Error(`ping returned ${res.httpStatus}: ${JSON.stringify(res.body)}`);
    } catch (error) {
      lastError = error;
    }
    await new Promise((resolve) => setTimeout(resolve, 300));
  }
  throw lastError ?? new Error("Functions emulator did not become ready in time.");
}

export async function getData(path) {
  const snap = await db.doc(path).get();
  return snap.exists ? snap.data() : null;
}

export async function listIds(collectionPath) {
  const snap = await db.collection(collectionPath).get();
  return snap.docs.map((docSnap) => docSnap.id);
}

export const VALID_INPUT = {
  spaceName: "Family of Youssef",
  recipientName: "Youssef Bennani",
  relationshipLabel: "Dad",
  fullName: "Sara Bennani",
};
