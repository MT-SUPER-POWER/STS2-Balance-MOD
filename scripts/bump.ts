#!/usr/bin/env bun
/**
 * Synchronize and bump versions across STS2-Balance-MOD project files.
 *
 * Usage:
 *   pnpm bump                  # Defaults to bumping patch (e.g. 0.6.0 -> 0.6.1)
 *   pnpm bump patch            # 0.6.0 -> 0.6.1 (or 0.6.1-beta.2 -> 0.6.1)
 *   pnpm bump minor            # 0.6.0 -> 0.7.0 (or 0.7.0-beta.2 -> 0.7.0)
 *   pnpm bump major            # 0.6.0 -> 1.0.0 (or 1.0.0-beta.2 -> 1.0.0)
 *   pnpm bump beta             # Start or increment -beta.N (e.g. 0.6.0 -> 0.6.1-beta.1 -> 0.6.1-beta.2)
 *   pnpm bump rc               # Start or switch to -rc.N (e.g. 0.6.1-beta.2 -> 0.6.1-rc.1)
 *   pnpm bump alpha            # Start or increment -alpha.N
 *   pnpm bump prepatch         # 0.6.0 -> 0.6.1-beta.1 (supports --preid <id> or second arg)
 *   pnpm bump preminor         # 0.6.0 -> 0.7.0-beta.1 (alias: pnpm bump minor beta)
 *   pnpm bump premajor         # 0.6.0 -> 1.0.0-beta.1 (alias: pnpm bump major beta)
 *   pnpm bump prerelease       # Increment current prerelease tag or start -beta.1
 *   pnpm bump release          # Graduate prerelease to stable (e.g. 0.6.1-beta.2 -> 0.6.1)
 *   pnpm bump 0.6.1-beta.1     # Set exact version (with or without leading 'v')
 *   pnpm bump beta --dry-run   # Preview version changes without writing files
 */

import { existsSync, readFileSync, writeFileSync } from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const MOD_CONFIG_FILE = "Sts2BalanceMod.json";
const WORKSHOP_CONFIG_FILE = "workshop/workshop.json";
const WORKSHOP_CONTENT_CONFIG_FILE = "workshop/content/Sts2BalanceMod.json";
const PACKAGE_JSON_FILE = "package.json";
const CHANGELOG_FILE = "CHANGELOG.md";

const PREID_RE = /^[0-9A-Za-z-]+$/;
const PRE_NAMED_TARGETS = new Set(["beta", "rc", "alpha"]);

export function readCurrentVersion(workspaceRoot = process.cwd()): string {
  const modJsonPath = path.join(workspaceRoot, MOD_CONFIG_FILE);
  if (existsSync(modJsonPath)) {
    try {
      const content = JSON.parse(readFileSync(modJsonPath, "utf8"));
      if (content.version) {
        return content.version.replace(/^v/, "").trim();
      }
    } catch {
      // fallback
    }
  }

  const pkgPath = path.join(workspaceRoot, PACKAGE_JSON_FILE);
  if (existsSync(pkgPath)) {
    try {
      const content = JSON.parse(readFileSync(pkgPath, "utf8"));
      if (content.version) {
        return content.version.replace(/^v/, "").trim();
      }
    } catch {
      // fallback
    }
  }

  return "0.1.0";
}

export function parseSemver(v: string): [number, number, number, string] {
  const cleaned = v.replace(/^v/, "").trim();
  const match = cleaned.match(
    /^(\d+)\.(\d+)\.(\d+)(?:-([0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*))?$/,
  );
  if (!match) {
    throw new Error(
      `Invalid semver version: "${v}". Expected format: X.Y.Z or X.Y.Z-tag`,
    );
  }
  return [Number(match[1]), Number(match[2]), Number(match[3]), match[4] || ""];
}

export function isPrereleaseVersion(v: string): boolean {
  const [, , , prerelease] = parseSemver(v);
  return prerelease.length > 0;
}

function validatePreid(preid: string): string {
  const cleaned = preid.trim();
  if (!PREID_RE.test(cleaned)) {
    throw new Error(
      `Invalid pre-release identifier: "${preid}". Expected alphanumeric characters or hyphens.`,
    );
  }
  return cleaned;
}

function escapeRegex(value: string): string {
  return value.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
}

function hasChangelogHeading(content: string, heading: string): boolean {
  const escaped = escapeRegex(heading);
  const headerRegex = new RegExp(`^##\\s+\\[?v?${escaped}\\]?(?:\\s|$)`, "m");
  return headerRegex.test(content);
}

export function calculateNextVersion(
  current: string,
  bumpTypeOrVersion: string,
  preidArg?: string,
): string {
  const [major, minor, patch, prerelease] = parseSemver(current);
  const preid = preidArg !== undefined ? validatePreid(preidArg) : "beta";
  const target = bumpTypeOrVersion.toLowerCase().trim();

  switch (target) {
    case "patch":
      return prerelease
        ? `${major}.${minor}.${patch}`
        : `${major}.${minor}.${patch + 1}`;
    case "minor":
      return prerelease && patch === 0
        ? `${major}.${minor}.0`
        : `${major}.${minor + 1}.0`;
    case "major":
      return prerelease && minor === 0 && patch === 0
        ? `${major}.0.0`
        : `${major + 1}.0.0`;
    case "release":
    case "stable":
      if (!prerelease) {
        throw new Error(
          `Current version v${current} is already a stable release. Use patch, minor, or major instead.`,
        );
      }
      return `${major}.${minor}.${patch}`;
    case "prepatch":
      return `${major}.${minor}.${patch + 1}-${preid}.1`;
    case "preminor":
      return `${major}.${minor + 1}.0-${preid}.1`;
    case "premajor":
      return `${major + 1}.0.0-${preid}.1`;
    case "prerelease":
    case "beta":
    case "rc":
    case "alpha": {
      let effectivePreid: string;
      if (PRE_NAMED_TARGETS.has(target)) {
        effectivePreid = target;
      } else if (preidArg !== undefined) {
        effectivePreid = preid;
      } else if (prerelease) {
        const existingMatch = /^([0-9A-Za-z-]+)(?:\.(\d+))?$/.exec(prerelease);
        effectivePreid = existingMatch ? existingMatch[1] : "beta";
      } else {
        effectivePreid = "beta";
      }

      if (!prerelease) {
        return `${major}.${minor}.${patch + 1}-${effectivePreid}.1`;
      }

      const numberedMatch = new RegExp(
        `^${escapeRegex(effectivePreid)}\\.(\\d+)$`,
      ).exec(prerelease);
      if (numberedMatch) {
        return `${major}.${minor}.${patch}-${effectivePreid}.${Number(numberedMatch[1]) + 1}`;
      }

      return `${major}.${minor}.${patch}-${effectivePreid}.1`;
    }
    default: {
      const cleaned = bumpTypeOrVersion.replace(/^v/, "").trim();
      parseSemver(cleaned); // validates format
      return cleaned;
    }
  }
}

export function bumpVersions(
  nextVersion: string,
  options: { workspaceRoot?: string; dryRun?: boolean } = {},
): void {
  const workspaceRoot = options.workspaceRoot ?? process.cwd();
  const dryRun = options.dryRun ?? false;
  const semver = nextVersion.replace(/^v/, "").trim();
  const [major, minor, patch, prerelease] = parseSemver(semver);
  const isPrerelease = prerelease.length > 0;
  const taggedVersion = `v${semver}`;

  const writeOrPreview = (
    relativePath: string,
    nextContent: string,
    label: string,
  ): void => {
    if (dryRun) {
      console.log(`  [dry-run] Would update ${relativePath} -> ${label}`);
      return;
    }
    writeFileSync(path.join(workspaceRoot, relativePath), nextContent, "utf8");
    console.log(`  ✓ Updated ${relativePath} -> ${label}`);
  };

  console.log(
    `\n🚀 ${dryRun ? "Previewing" : "Synchronizing"} versions to ${taggedVersion} (${semver})...\n`,
  );

  // 1. Update Sts2BalanceMod.json
  const modJsonPath = path.join(workspaceRoot, MOD_CONFIG_FILE);
  if (existsSync(modJsonPath)) {
    const raw = readFileSync(modJsonPath, "utf8");
    const updated = raw.replace(
      /("version":\s*")[^"]+(")/,
      `$1${taggedVersion}$2`,
    );
    writeOrPreview(MOD_CONFIG_FILE, updated, taggedVersion);
  }

  // 2. Update workshop/workshop.json & workshop/content/Sts2BalanceMod.json (stable releases only)
  const workshopPath = path.join(workspaceRoot, WORKSHOP_CONFIG_FILE);
  if (existsSync(workshopPath)) {
    if (isPrerelease) {
      console.log(
        `  ↷ Skipped ${WORKSHOP_CONFIG_FILE} (pre-release does not update Steam Workshop)`,
      );
    } else {
      const raw = readFileSync(workshopPath, "utf8");
      let updated = raw.replace(
        /("title":\s*"STS2 Balance MOD \[)[^\]]+(\]\s*\|\s*《杀戮尖塔2》平衡调整 Mod")/,
        `$1${taggedVersion}$2`,
      );
      updated = updated.replace(
        /("changeNote":\s*"https:\/\/github\.com\/MT-SUPER-POWER\/STS2-Balance-MOD\/releases\/tag\/)[^"]+(")/,
        `$1${taggedVersion}$2`,
      );
      writeOrPreview(WORKSHOP_CONFIG_FILE, updated, taggedVersion);
    }
  }

  const workshopContentModPath = path.join(
    workspaceRoot,
    WORKSHOP_CONTENT_CONFIG_FILE,
  );
  if (existsSync(workshopContentModPath)) {
    if (isPrerelease) {
      console.log(
        `  ↷ Skipped ${WORKSHOP_CONTENT_CONFIG_FILE} (pre-release does not update Steam Workshop)`,
      );
    } else {
      const raw = readFileSync(workshopContentModPath, "utf8");
      const updated = raw.replace(
        /("version":\s*")[^"]+(")/,
        `$1${taggedVersion}$2`,
      );
      writeOrPreview(WORKSHOP_CONTENT_CONFIG_FILE, updated, taggedVersion);
    }
  }

  // 3. Update package.json
  const pkgPath = path.join(workspaceRoot, PACKAGE_JSON_FILE);
  if (existsSync(pkgPath)) {
    const raw = readFileSync(pkgPath, "utf8");
    let updated: string;
    if (/"version":\s*"[^"]+"/.test(raw)) {
      updated = raw.replace(/("version":\s*")[^"]+(")/, `$1${semver}$2`);
    } else {
      updated = raw.replace(
        /("name":\s*"[^"]+",)/,
        `$1\n  "version": "${semver}",`,
      );
    }
    writeOrPreview(PACKAGE_JSON_FILE, updated, semver);
  }

  // 4. Verify CHANGELOG.md entry (pre-releases also accept base version or Unreleased fallback)
  const changelogPath = path.join(workspaceRoot, CHANGELOG_FILE);
  if (existsSync(changelogPath)) {
    const changelogContent = readFileSync(changelogPath, "utf8");
    const baseVersion = `${major}.${minor}.${patch}`;
    if (hasChangelogHeading(changelogContent, semver)) {
      console.log(`  ✓ Found section for ${taggedVersion} in ${CHANGELOG_FILE}`);
    } else if (isPrerelease && hasChangelogHeading(changelogContent, baseVersion)) {
      console.log(
        `  ✓ Found fallback section for v${baseVersion} in ${CHANGELOG_FILE}`,
      );
    } else if (isPrerelease && hasChangelogHeading(changelogContent, "Unreleased")) {
      console.log(
        `  ✓ Found fallback section for [Unreleased] in ${CHANGELOG_FILE}`,
      );
    } else {
      console.warn(
        `  ⚠️  Warning: No "## ${taggedVersion}" section found in ${CHANGELOG_FILE}. Don't forget to document your changes!`,
      );
    }
  }

  console.log(
    `\n✨ ${dryRun ? "Dry run complete for" : "Successfully bumped all target project files to"} ${taggedVersion}!\n`,
  );
  if (isPrerelease) {
    console.log(
      `💡 Next recommended pre-release steps (triggers Prerelease Mod):`,
    );
    console.log(`   git add Sts2BalanceMod.json package.json`);
    console.log(`   git commit -m "chore: prerelease ${taggedVersion}"`);
    console.log(`   git tag ${taggedVersion}`);
    console.log(`   git push origin dev ${taggedVersion}\n`);
  } else {
    console.log(`💡 Next recommended release steps (triggers Release Mod):`);
    console.log(`   git add .`);
    console.log(`   git commit -m "chore: release ${taggedVersion}"`);
    console.log(`   git tag ${taggedVersion}`);
    console.log(`   git push origin main ${taggedVersion}\n`);
  }
}

export function parseCliArgs(argv: string[]): {
  help: boolean;
  dryRun: boolean;
  preid?: string;
  target: string;
} {
  let help = false;
  let dryRun = false;
  let preid: string | undefined;
  const positionals: string[] = [];

  for (let i = 0; i < argv.length; i++) {
    const arg = argv[i];
    if (arg === "--help" || arg === "-h") {
      help = true;
    } else if (arg === "--dry-run" || arg === "-n") {
      dryRun = true;
    } else if (arg === "--preid") {
      const value = argv[++i];
      if (!value) {
        throw new Error("Missing value for --preid");
      }
      preid = value;
    } else if (arg.startsWith("--preid=")) {
      const value = arg.slice("--preid=".length);
      if (!value) {
        throw new Error("Missing value for --preid");
      }
      preid = value;
    } else if (arg.startsWith("-")) {
      throw new Error(`Unknown option: ${arg}`);
    } else {
      positionals.push(arg);
    }
  }

  let target = positionals[0] || "patch";
  if (positionals.length >= 2) {
    if (positionals.length > 2) {
      throw new Error(`Unexpected extra arguments: ${positionals.slice(2).join(" ")}`);
    }
    const first = positionals[0].toLowerCase().trim();
    const second = positionals[1].toLowerCase().trim();
    if (["patch", "minor", "major"].includes(first) && PRE_NAMED_TARGETS.has(second)) {
      target = `pre${first}`;
      preid = preid ?? second;
    } else if (["prepatch", "preminor", "premajor", "prerelease"].includes(first)) {
      target = first;
      preid = preid ?? positionals[1];
    } else {
      throw new Error(`Unexpected argument combination: ${positionals.join(" ")}`);
    }
  }

  return { help, dryRun, preid, target };
}

const isMain =
  Boolean(import.meta.main) ||
  (Boolean(process.argv[1]) &&
    path.resolve(process.argv[1]) === path.resolve(fileURLToPath(import.meta.url)));

if (isMain) {
  const parsed = parseCliArgs(process.argv.slice(2));

  if (parsed.help) {
    console.log(`
STS2 Balance MOD Version Bumper

Usage:
  pnpm bump                  # Defaults to bumping patch (e.g. 0.6.0 -> 0.6.1)
  pnpm bump patch            # 0.6.0 -> 0.6.1 (or graduate 0.6.1-beta.2 -> 0.6.1)
  pnpm bump minor            # 0.6.0 -> 0.7.0 (or graduate 0.7.0-beta.2 -> 0.7.0)
  pnpm bump major            # 0.6.0 -> 1.0.0 (or graduate 1.0.0-beta.2 -> 1.0.0)
  pnpm bump beta             # Start or increment -beta.N (e.g. 0.6.0 -> 0.6.1-beta.1)
  pnpm bump rc               # Start or switch to -rc.N (e.g. 0.6.1-beta.2 -> 0.6.1-rc.1)
  pnpm bump alpha            # Start or increment -alpha.N
  pnpm bump prepatch         # 0.6.0 -> 0.6.1-beta.1
  pnpm bump preminor         # 0.6.0 -> 0.7.0-beta.1 (alias: pnpm bump minor beta)
  pnpm bump premajor         # 0.6.0 -> 1.0.0-beta.1 (alias: pnpm bump major beta)
  pnpm bump prerelease       # Increment current prerelease tag or start -beta.1
  pnpm bump release          # Graduate prerelease to stable (0.6.1-beta.2 -> 0.6.1)
  pnpm bump <version>        # Set explicit version (e.g. 0.6.1-beta.1 or v0.6.1)

Options:
  --preid <id>               # Custom pre-release identifier (default: beta)
  -n, --dry-run              # Preview changes without modifying any files
  -h, --help                 # Show this help

Target files:
  - Sts2BalanceMod.json
  - package.json
  - workshop/workshop.json (stable releases only)
  - (optional) workshop/content/Sts2BalanceMod.json (stable releases only)
`);
    process.exit(0);
  }

  const current = readCurrentVersion();
  const next = calculateNextVersion(current, parsed.target, parsed.preid);

  console.log(`Current version: v${current}`);
  bumpVersions(next, { dryRun: parsed.dryRun });
}
