// Fails fast with a clear message when a test suite is started under the
// wrong Node.js version.
// - Rules tests need Node >= 24.12 (requirement of @firebase/rules-unit-testing@6).
// - Function tests must run on Node 22, the functions runtime in functions/package.json.

const mode = process.argv[2];
const [majorText, minorText] = process.versions.node.split(".");
const major = Number(majorText);
const minor = Number(minorText ?? "0");

if (mode === "rules") {
  if (major < 24 || (major === 24 && minor < 12)) {
    console.error(
      `test:rules requires Node >= 24.12 (found v${process.versions.node}). ` +
        "Run it with Node 24, for example: nvm use 24 && npm run test:rules",
    );
    process.exit(1);
  }
} else if (mode === "functions") {
  if (major !== 22) {
    console.error(
      `test:functions requires Node 22 to match the functions runtime ` +
        `(found v${process.versions.node}). ` +
        "Run it with Node 22, for example: nvm use 22 && npm run test:functions",
    );
    process.exit(1);
  }
} else {
  console.error("Usage: node require-node.mjs <rules|functions>");
  process.exit(1);
}
