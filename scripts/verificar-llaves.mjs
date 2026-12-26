// Searches this project and its compiled APK for the secret values in the
// POS's .env.local. Prints only names and "found / not found", never values.
//
//   node scripts/verificar-llaves.mjs
import { existsSync, readdirSync, readFileSync } from "node:fs";
import { dirname, join, relative } from "node:path";
import { fileURLToPath } from "node:url";
import { inflateRawSync } from "node:zlib";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const envPath = join(root, "..", "pos-minimarket", ".env.local");
const apkPath = join(root, "build", "app", "outputs", "flutter-apk", "app-debug.apk");
// Settings that are not secret and may legitimately repeat elsewhere.
const PUBLIC = new Set([
  "AUTH_TRUST_HOST", "AWS_REGION", "STORAGE_BUCKET", "MOTOR_URL", "WHATSAPP_API_VERSION", "DB_POOL_MAX", "DNI_PROVIDER",
]);

const secrets = [];
for (const line of readFileSync(envPath, "utf8").split(/\r?\n/)) {
  const match = /^\s*([A-Z0-9_]+)\s*=\s*(.*?)\s*$/.exec(line);
  if (!match || PUBLIC.has(match[1])) continue;
  const value = match[2].replace(/^(["'])(.*)\1$/, "$2");
  if (value.length >= 6) secrets.push({ name: match[1], value });
  // A connection string's password also counts on its own.
  const password = /^\w+:\/\/[^:/]+:([^@]+)@/.exec(value)?.[1];
  if (password) {
    for (const v of new Set([password, decodeURIComponent(password)])) {
      secrets.push({ name: `${match[1]} (contraseña)`, value: v });
    }
  }
}
if (secrets.length === 0) throw new Error("No se leyó ninguna llave de .env.local");

const found = [];
function check(where, bytes) {
  for (const { name, value } of secrets) {
    if (bytes.includes(Buffer.from(value, "utf8")) || bytes.includes(Buffer.from(value, "utf16le"))) {
      found.push(`${name} en ${where}`);
    }
  }
}

let files = 0;
const SKIP = new Set(["build", ".dart_tool", ".gradle", ".git", ".kotlin"]);
(function walk(dir) {
  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    if (SKIP.has(entry.name)) continue;
    const path = join(dir, entry.name);
    if (entry.isDirectory()) walk(path);
    else if (entry.isFile()) {
      check(relative(root, path), readFileSync(path));
      files++;
    }
  }
})(root);

// An APK is a zip: every entry is read uncompressed.
let entries = 0;
if (!existsSync(apkPath)) {
  console.error("Falta el APK: compila primero con flutter build apk --debug");
  process.exit(2);
}
const apk = readFileSync(apkPath);
const end = apk.lastIndexOf(Buffer.from([0x50, 0x4b, 5, 6]));
let at = apk.readUInt32LE(end + 16);
for (let i = apk.readUInt16LE(end + 10); i > 0; i--) {
  const method = apk.readUInt16LE(at + 10);
  const size = apk.readUInt32LE(at + 20);
  const nameLength = apk.readUInt16LE(at + 28);
  const local = apk.readUInt32LE(at + 42);
  const name = apk.toString("utf8", at + 46, at + 46 + nameLength);
  const start = local + 30 + apk.readUInt16LE(local + 26) + apk.readUInt16LE(local + 28);
  const data = apk.subarray(start, start + size);
  check(`APK: ${name}`, method === 8 ? inflateRawSync(data) : data);
  entries++;
  at += 46 + nameLength + apk.readUInt16LE(at + 30) + apk.readUInt16LE(at + 32);
}

console.log(`Llaves buscadas: ${secrets.length} · archivos: ${files} · dentro del APK: ${entries}`);
if (found.length > 0) {
  console.error(`ENCONTRADAS:\n- ${found.join("\n- ")}`);
  process.exit(1);
}
console.log("No encontrada ninguna llave.");
