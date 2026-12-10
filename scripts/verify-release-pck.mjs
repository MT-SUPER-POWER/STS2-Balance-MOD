import { readFile, readdir } from "node:fs/promises";
import path from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";

const monsterRoot = fileURLToPath(
  new URL("../Sts2BalanceMod/monsters/", import.meta.url),
);
const wheelTextures = ["wheel.png", "wheelArrow.png", "spinButton.png"];
const manifestName = "Sts2BalanceMod.json";

// Godot 4.5's standalone, unencrypted PCK v3 uses relative file offsets.
function readPackDirectory(pack) {
  if (
    pack.length < 112 ||
    pack.toString("ascii", 0, 4) !== "GDPC" ||
    pack.readUInt32LE(4) !== 3 ||
    pack.readUInt32LE(20) !== 2
  ) {
    throw new Error("Expected a standalone unencrypted Godot PCK v3.");
  }

  const base = Number(pack.readBigUInt64LE(24));
  const directory = Number(pack.readBigUInt64LE(32));
  if (base < 112 || directory < base || directory > pack.length - 4) {
    throw new Error("Invalid PCK directory offset.");
  }

  const count = pack.readUInt32LE(directory);
  let cursor = directory + 4;
  const entries = new Map();
  for (let index = 0; index < count; index++) {
    const nameLength = pack.readUInt32LE(cursor);
    cursor += 4;
    const entry = cursor + nameLength;
    if (nameLength === 0 || entry + 36 > pack.length) {
      throw new Error("Truncated PCK directory entry.");
    }
    const name = pack
      .toString("utf8", cursor, entry)
      .replace(/\0+$/, "")
      .replace(/^res:\/\//, "");
    const start = base + Number(pack.readBigUInt64LE(entry));
    const size = Number(pack.readBigUInt64LE(entry + 8));
    if (start > directory || size > directory - start) {
      throw new Error(`Invalid PCK entry bounds: ${name}`);
    }
    entries.set(name, pack.subarray(start, start + size));
    // Offset, size, MD5 and flags.
    cursor = entry + 36;
  }
  return entries;
}

export async function verifyReleasePck(packPath) {
  const entries = readPackDirectory(await readFile(packPath));
  const spinePaths = (await readdir(monsterRoot, { recursive: true }))
    .filter((name) => /\.(spatlas|spskel)$/.test(name))
    .map((name) => `Sts2BalanceMod/monsters/${name.split(path.sep).join("/")}`);

  const missing = spinePaths.filter((name) => !entries.get(name)?.length);
  for (const name of wheelTextures) {
    const resource = `Sts2BalanceMod/images/event_extras/${name}`;
    const remap = entries.get(`${resource}.import`)?.toString("utf8");
    const target = remap?.match(/^path="res:\/\/([^"]+)"/m)?.[1];
    if (!target || !entries.get(target)?.length) {
      missing.push(resource);
    }
  }
  if (missing.length) {
    throw new Error(
      `PCK is missing required assets:\n  ${missing.join("\n  ")}`,
    );
  }

  const embeddedManifest = entries.get(manifestName);
  if (!embeddedManifest) {
    throw new Error(`PCK is missing ${manifestName}.`);
  }
  const bundled = JSON.parse(
    embeddedManifest.toString("utf8").replace(/^\uFEFF/, ""),
  );
  const adjacent = JSON.parse(
    (
      await readFile(path.join(path.dirname(packPath), manifestName), "utf8")
    ).replace(/^\uFEFF/, ""),
  );
  if (bundled.id !== adjacent.id || bundled.version !== adjacent.version) {
    throw new Error(
      `PCK manifest is ${bundled.id} ${bundled.version}; expected ${adjacent.id} ${adjacent.version}. Re-export the release bundle.`,
    );
  }

  console.log(
    `Verified PCK manifest, ${spinePaths.length} Spine files and ${wheelTextures.length} wheel textures.`,
  );
}

if (
  process.argv[1] &&
  import.meta.url === pathToFileURL(process.argv[1]).href
) {
  try {
    if (!process.argv[2])
      throw new Error("Usage: node scripts/verify-release-pck.mjs <pck>");
    await verifyReleasePck(process.argv[2]);
  } catch (error) {
    console.error(error.message);
    process.exitCode = 1;
  }
}
