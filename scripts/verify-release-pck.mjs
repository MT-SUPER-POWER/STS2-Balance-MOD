import { readFile, readdir } from "node:fs/promises";
import path from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";

const monsterRoot = fileURLToPath(
  new URL("../Sts2BalanceMod/monsters/", import.meta.url),
);
const requiredResources = [
  "vfx/vfx.atlas",
  "scenes/events/custom/pearl_dive/minigame.tscn",
  "scenes/events/custom/pearl_dive/vfx.tscn",
  "scenes/events/custom/pearl_dive/board.gd",
  "scenes/events/custom/pearl_dive/shoal.gd",
  "scenes/events/custom/pearl_dive/clam.tscn",
  "scenes/events/custom/pearl_dive/tide_clam.glb",
  "images/event_extras/cardui4.png",
  "images/event_extras/wheel.png",
  "images/event_extras/wheelArrow.png",
  "images/event_extras/spinButton.png",
  "images/events/MatchAndKeep.png",
  "images/events/WheelOfChange.png",
  "sfx/events/wheel.ogg",
  "scenes/events/event_illustration.gd",
  "scenes/events/minigame_background.gd",
  "scenes/events/custom/match_and_keep/minigame.tscn",
  "scenes/events/custom/match_and_keep/vfx.tscn",
  "scenes/events/custom/match_and_keep/candlelight.gdshader",
  "scenes/events/custom/match_and_keep/flame.gdshader",
  "scenes/events/custom/match_and_keep/flame_motion.gdshaderinc",
  "scenes/events/custom/match_and_keep/card_slot.tscn",
  "scenes/events/custom/match_and_keep/board.gd",
  "scenes/events/custom/wheel_of_change/minigame.tscn",
  "scenes/events/custom/wheel_of_change/vfx.tscn",
  "scenes/events/custom/wheel_of_change/stage_lights.gdshader",
  "scenes/events/custom/wheel_of_change/wheel.gd",
  "scenes/cards/witch_form/vfx.tscn",
  "scenes/cards/witch_form/art/thread_wisp.glb",
];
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

function verifyLocalizations(entries) {
  const read = (lang, table) => {
    const key = `Sts2BalanceMod/localization/${lang}/${table}`;
    if (!entries.has(key)) throw new Error(`Missing translation table: ${key}`);
    return JSON.parse(
      entries
        .get(key)
        .toString("utf8")
        .replace(/^\uFEFF/, ""),
    );
  };
  const variables = (text) =>
    [
      ...new Set([...text.matchAll(/\{(\w+)[:}]/g)].map((m) => m[1])),
      ...(text.match(/%d/g) ?? []),
    ]
      .sort()
      .join(",");
  const tables = [...entries.keys()]
    .filter((p) => /^Sts2BalanceMod\/localization\/eng\/[^/]+\.json$/.test(p))
    .map((p) => path.basename(p));
  if (!tables.includes("events.json") || !tables.includes("settings_ui.json"))
    throw new Error("Missing event or settings localization.");
  for (const table of tables) {
    const en = read("eng", table);
    for (const lang of ["zhs", "ita", "rus"]) {
      const localized = read(lang, table);
      for (const key of new Set([
        ...Object.keys(en),
        ...Object.keys(localized),
      ])) {
        if (
          typeof en[key] !== "string" ||
          typeof localized[key] !== "string" ||
          variables(en[key]) !== variables(localized[key]) ||
          (en[key] && !localized[key])
        ) {
          throw new Error(
            `Invalid translation or placeholders: ${lang}/${table} ${key}`,
          );
        }
      }
    }
  }
}

export async function verifyReleasePck(packPath) {
  const entries = readPackDirectory(await readFile(packPath));
  const spinePaths = (await readdir(monsterRoot, { recursive: true }))
    .filter((name) => /\.(spatlas|spskel)$/.test(name))
    .map((name) => `Sts2BalanceMod/monsters/${name.split(path.sep).join("/")}`);

  const resources = new Set(
    requiredResources.map((p) => `Sts2BalanceMod/${p}`),
  );
  const sceneRoot = fileURLToPath(
    new URL("../Sts2BalanceMod/scenes/", import.meta.url),
  );
  for (const file of await readdir(sceneRoot, { recursive: true })) {
    const name = file.split(path.sep).join("/");
    if (
      /^(encounters\/[^/]+|events\/custom\/[^/]+\/(vfx|minigame))\.tscn$/.test(
        name,
      )
    )
      resources.add(`Sts2BalanceMod/scenes/${name}`);
  }
  for (const [name, data] of entries) {
    if (!name.startsWith("Sts2BalanceMod/")) continue;
    if (
      name.includes("/preview/") ||
      name.startsWith("Sts2BalanceMod/scenes/events/default_event_layout.")
    )
      throw new Error(`Preview-only resource in PCK: ${name}`);
    // Type-based lookups are case-sensitive in the pack, even on Windows.
    if (
      /^Sts2BalanceMod\/images\/(events|relics|powers|card_portraits)\/.*\.png(\.import)?$/.test(
        name,
      ) &&
      /^[a-z]/.test(path.basename(name))
    )
      throw new Error(`Expected a PascalCase asset name: ${name}`);
    if (/\.(tscn|tres|gdshader)$/.test(name)) {
      for (const [, ref] of data
        .toString("utf8")
        .matchAll(/"res:\/\/(Sts2BalanceMod\/[^"]+)"/g))
        resources.add(ref);
    } else if (/\.(import|remap)$/.test(name)) {
      resources.add(name.replace(/\.(import|remap)$/, ""));
    }
  }
  const missing = spinePaths.filter((name) => !entries.get(name)?.length);
  for (const resource of resources) {
    const remap = (
      entries.get(`${resource}.import`) ?? entries.get(`${resource}.remap`)
    )?.toString("utf8");
    if (!remap && entries.get(resource)?.length) continue;
    const target = remap?.match(/^path(?:\.\w+)?="res:\/\/([^"]+)"/m)?.[1];
    if (!target || !entries.get(target)?.length) {
      missing.push(resource);
    }
  }
  if (missing.length) {
    throw new Error(
      `PCK is missing required assets:\n  ${missing.join("\n  ")}`,
    );
  }

  verifyLocalizations(entries);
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
    `Verified PCK manifest, ${spinePaths.length} Spine files, ${resources.size} resources and 4 locales.`,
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
