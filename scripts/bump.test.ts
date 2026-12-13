import assert from "node:assert/strict";
import { mkdtempSync, mkdirSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import path from "node:path";
import { test } from "node:test";
import {
  bumpVersions,
  calculateNextVersion,
  isPrereleaseVersion,
  parseCliArgs,
  parseSemver,
} from "./bump.ts";

test("parseSemver and isPrereleaseVersion handle stable and pre-release versions", () => {
  assert.deepEqual(parseSemver("v0.6.0"), [0, 6, 0, ""]);
  assert.deepEqual(parseSemver("0.6.1-beta.2"), [0, 6, 1, "beta.2"]);
  assert.equal(isPrereleaseVersion("v0.6.0"), false);
  assert.equal(isPrereleaseVersion("v0.6.1-beta.1"), true);
  assert.throws(() => parseSemver("v0.6"), /Invalid semver/);
});

test("calculateNextVersion handles stable increments", () => {
  assert.equal(calculateNextVersion("0.6.0", "patch"), "0.6.1");
  assert.equal(calculateNextVersion("0.6.0", "minor"), "0.7.0");
  assert.equal(calculateNextVersion("0.6.0", "major"), "1.0.0");
  assert.equal(calculateNextVersion("0.6.0", "v0.6.5"), "0.6.5");
});

test("calculateNextVersion starts pre-releases from stable versions", () => {
  assert.equal(calculateNextVersion("0.6.0", "beta"), "0.6.1-beta.1");
  assert.equal(calculateNextVersion("0.6.0", "rc"), "0.6.1-rc.1");
  assert.equal(calculateNextVersion("0.6.0", "alpha"), "0.6.1-alpha.1");
  assert.equal(calculateNextVersion("0.6.0", "prerelease"), "0.6.1-beta.1");
  assert.equal(calculateNextVersion("0.6.0", "prepatch"), "0.6.1-beta.1");
  assert.equal(calculateNextVersion("0.6.0", "preminor"), "0.7.0-beta.1");
  assert.equal(calculateNextVersion("0.6.0", "premajor"), "1.0.0-beta.1");
  assert.equal(calculateNextVersion("0.6.0", "preminor", "rc"), "0.7.0-rc.1");
});

test("calculateNextVersion increments and transitions existing pre-releases", () => {
  assert.equal(calculateNextVersion("0.6.1-beta.1", "beta"), "0.6.1-beta.2");
  assert.equal(calculateNextVersion("0.6.1-beta", "beta"), "0.6.1-beta.1");
  assert.equal(calculateNextVersion("0.6.1-alpha.2", "beta"), "0.6.1-beta.1");
  assert.equal(calculateNextVersion("0.6.1-beta.2", "rc"), "0.6.1-rc.1");
  assert.equal(calculateNextVersion("0.6.1-rc.1", "prerelease"), "0.6.1-rc.2");
});

test("calculateNextVersion graduates pre-releases to stable releases", () => {
  assert.equal(calculateNextVersion("0.6.1-beta.2", "release"), "0.6.1");
  assert.equal(calculateNextVersion("0.6.1-rc.1", "stable"), "0.6.1");
  assert.equal(calculateNextVersion("0.6.1-beta.2", "patch"), "0.6.1");
  assert.equal(calculateNextVersion("0.7.0-beta.2", "minor"), "0.7.0");
  assert.equal(calculateNextVersion("0.6.1-beta.2", "minor"), "0.7.0");
  assert.equal(calculateNextVersion("1.0.0-beta.2", "major"), "1.0.0");
  assert.equal(calculateNextVersion("0.6.1-beta.2", "major"), "1.0.0");
});

test("calculateNextVersion rejects invalid transitions and identifiers", () => {
  assert.throws(() => calculateNextVersion("0.6.0", "release"), /already a stable release/);
  assert.throws(() => calculateNextVersion("0.6.0", "preminor", "bad.id"), /Invalid pre-release identifier/);
  assert.throws(() => calculateNextVersion("0.6.0", "not-a-version"), /Invalid semver/);
});

test("parseCliArgs supports convenience pairs and dry-run flags", () => {
  assert.deepEqual(parseCliArgs(["minor", "beta", "--dry-run"]), {
    help: false,
    dryRun: true,
    preid: "beta",
    target: "preminor",
  });
  assert.deepEqual(parseCliArgs(["preminor", "rc", "-n"]), {
    help: false,
    dryRun: true,
    preid: "rc",
    target: "preminor",
  });
  assert.deepEqual(parseCliArgs(["beta", "--preid=rc"]), {
    help: false,
    dryRun: false,
    preid: "rc",
    target: "beta",
  });
});

function createTempWorkspace(): string {
  const dir = mkdtempSync(path.join(tmpdir(), "sts2-bump-test-"));
  mkdirSync(path.join(dir, "workshop", "content"), { recursive: true });
  writeFileSync(
    path.join(dir, "Sts2BalanceMod.json"),
    JSON.stringify({ id: "Sts2BalanceMod", version: "v0.6.0" }, null, 2) + "\n",
    "utf8",
  );
  writeFileSync(
    path.join(dir, "package.json"),
    JSON.stringify({ name: "sts2-balance-mod", version: "0.6.0" }, null, 2) + "\n",
    "utf8",
  );
  writeFileSync(
    path.join(dir, "workshop", "workshop.json"),
    JSON.stringify(
      {
        title: "STS2 Balance MOD [v0.6.0] | 《杀戮尖塔2》平衡调整 Mod",
        changeNote: "https://github.com/MT-SUPER-POWER/STS2-Balance-MOD/releases/tag/v0.6.0",
      },
      null,
      2,
    ) + "\n",
    "utf8",
  );
  writeFileSync(
    path.join(dir, "workshop", "content", "Sts2BalanceMod.json"),
    JSON.stringify({ id: "Sts2BalanceMod", version: "v0.6.0" }, null, 2) + "\n",
    "utf8",
  );
  writeFileSync(
    path.join(dir, "CHANGELOG.md"),
    "# Changelog\n\n## [Unreleased]\n\n- Test entry\n\n## v0.6.0\n\n- Base entry\n",
    "utf8",
  );
  return dir;
}

test("bumpVersions handles dry-run, pre-release workshop skipping, and stable updates", () => {
  const dir = createTempWorkspace();
  try {
    const readJson = (rel: string): Record<string, unknown> =>
      JSON.parse(readFileSync(path.join(dir, rel), "utf8"));

    bumpVersions("0.6.1-beta.1", { workspaceRoot: dir, dryRun: true });
    assert.equal(readJson("Sts2BalanceMod.json").version, "v0.6.0");
    assert.equal(readJson("package.json").version, "0.6.0");

    bumpVersions("0.6.1-beta.1", { workspaceRoot: dir });
    assert.equal(readJson("Sts2BalanceMod.json").version, "v0.6.1-beta.1");
    assert.equal(readJson("package.json").version, "0.6.1-beta.1");
    assert.equal(
      readJson("workshop/workshop.json").title,
      "STS2 Balance MOD [v0.6.0] | 《杀戮尖塔2》平衡调整 Mod",
    );
    assert.equal(readJson("workshop/content/Sts2BalanceMod.json").version, "v0.6.0");

    bumpVersions("0.6.1", { workspaceRoot: dir });
    assert.equal(readJson("Sts2BalanceMod.json").version, "v0.6.1");
    assert.equal(readJson("package.json").version, "0.6.1");
    assert.equal(
      readJson("workshop/workshop.json").title,
      "STS2 Balance MOD [v0.6.1] | 《杀戮尖塔2》平衡调整 Mod",
    );
    assert.equal(
      readJson("workshop/workshop.json").changeNote,
      "https://github.com/MT-SUPER-POWER/STS2-Balance-MOD/releases/tag/v0.6.1",
    );
    assert.equal(readJson("workshop/content/Sts2BalanceMod.json").version, "v0.6.1");
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
});
