import test from "node:test";
import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { createRequire } from "node:module";
import { readFileSync } from "node:fs";
import { dirname, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));
const functionsDir = resolve(here, "..");
const seedScript = resolve(functionsDir, "lib/dev/seed.js");

function runSeedWithEnv(overrides) {
  const env = { ...process.env };
  delete env.FIRESTORE_EMULATOR_HOST;
  delete env.FIREBASE_AUTH_EMULATOR_HOST;
  Object.assign(env, overrides);
  return spawnSync(process.execPath, [seedScript], {
    cwd: functionsDir,
    env,
    encoding: "utf8",
    timeout: 15000,
  });
}

test("seed refuses to run without either emulator environment variable", () => {
  const result = runSeedWithEnv({});
  assert.notEqual(result.status, 0);
  assert.match(result.stderr, /Refusing to seed/);
});

test("seed refuses to run with only FIRESTORE_EMULATOR_HOST set", () => {
  const result = runSeedWithEnv({ FIRESTORE_EMULATOR_HOST: "127.0.0.1:8080" });
  assert.notEqual(result.status, 0);
  assert.match(result.stderr, /Refusing to seed/);
});

test("seed refuses to run with only FIREBASE_AUTH_EMULATOR_HOST set", () => {
  const result = runSeedWithEnv({ FIREBASE_AUTH_EMULATOR_HOST: "127.0.0.1:9099" });
  assert.notEqual(result.status, 0);
  assert.match(result.stderr, /Refusing to seed/);
});

test("seed is never imported or exported by functions/src/index.ts", () => {
  const require = createRequire(import.meta.url);
  const functions = require(resolve(functionsDir, "lib/index.js"));
  const exported = Object.keys(functions).sort();
  assert.deepEqual(exported, [
    "acceptInvitation",
    "confirmDose",
    "createFamilySpace",
    "createInvitation",
    "generateDoses",
    "markMissedDoses",
    "ping",
  ]);
  assert.equal(exported.includes("seed"), false);

  const indexSource = readFileSync(resolve(functionsDir, "src/index.ts"), "utf8");
  assert.equal(/dev\/seed|\bseed\b/.test(indexSource), false);

  const indexCompiled = readFileSync(resolve(functionsDir, "lib/index.js"), "utf8");
  assert.equal(/dev\/seed/.test(indexCompiled), false);
});
