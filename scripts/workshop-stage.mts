#!/usr/bin/env node
import { spawnSync } from "node:child_process";
import { copyFile, mkdir, readFile, rm, stat } from "node:fs/promises";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { parseArgs } from "node:util";
import { verifyReleasePck } from "./verify-release-pck.mjs";

interface ModManifest {
  id: string;
  version: string;
}

interface StagedFile {
  name: string;
  src: string;
  size: number;
}

const repoRoot = fileURLToPath(new URL("..", import.meta.url));
const distDir = path.join(repoRoot, "dist", "Sts2BalanceMod");
const contentDir = path.join(repoRoot, "workshop", "content");
const requiredFiles = [
  "Sts2BalanceMod.dll",
  "Sts2BalanceMod.pck",
  "Sts2BalanceMod.json",
] as const;

const help = `Usage: pnpm workshop:stage [options]

  --skip-build    Skip dotnet publish -c Release and stage existing dist/Sts2BalanceMod/
  -h, --help      Show this help
`;

async function readManifest(filePath: string): Promise<ModManifest> {
  const raw = (await readFile(filePath, "utf8")).replace(/^\uFEFF/, "");
  return JSON.parse(raw) as ModManifest;
}

function formatBytes(bytes: number): string {
  if (bytes < 1024) return `${bytes} B`;
  if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(1)} KiB`;
  return `${(bytes / (1024 * 1024)).toFixed(2)} MiB`;
}

async function main(): Promise<void> {
  const { values } = parseArgs({
    options: {
      "skip-build": { type: "boolean", default: false },
      help: { type: "boolean", short: "h", default: false },
    },
    allowPositionals: false,
  });

  if (values.help) {
    console.log(help);
    return;
  }

  if (!values["skip-build"]) {
    console.log("Running dotnet publish -c Release...");
    const result = spawnSync("dotnet", ["publish", "-c", "Release"], {
      cwd: repoRoot,
      stdio: "inherit",
    });
    if (result.error) throw result.error;
    if (result.status !== 0) {
      process.exitCode = result.status ?? 1;
      return;
    }
  }

  const rootManifest = await readManifest(
    path.join(repoRoot, "Sts2BalanceMod.json"),
  );
  const distManifest = await readManifest(
    path.join(distDir, "Sts2BalanceMod.json"),
  );

  if (
    distManifest.id !== rootManifest.id ||
    distManifest.version !== rootManifest.version
  ) {
    throw new Error(
      `Release manifest is ${distManifest.id} ${distManifest.version}; expected ${rootManifest.id} ${rootManifest.version}. Rebuild before staging.`,
    );
  }

  const fileStats: StagedFile[] = [];
  for (const name of requiredFiles) {
    const src = path.join(distDir, name);
    const info = await stat(src).catch(() => null);
    if (!info || !info.isFile() || info.size === 0) {
      throw new Error(`Missing or empty release artifact: ${src}`);
    }
    fileStats.push({ name, src, size: info.size });
  }

  await verifyReleasePck(path.join(distDir, "Sts2BalanceMod.pck"));
  await rm(contentDir, { recursive: true, force: true });
  await mkdir(contentDir, { recursive: true });

  console.log(
    `\nStaged ${distManifest.id} ${distManifest.version} -> ${contentDir}`,
  );
  for (const file of fileStats) {
    const dest = path.join(contentDir, file.name);
    await copyFile(file.src, dest);
    console.log(`  ✓ ${file.name} (${formatBytes(file.size)})`);
  }

  console.log("\nNext steps:");
  console.log(
    "  pnpm workshop:publish --dry-run        # Preview content-only",
  );
  console.log(
    "  pnpm workshop:publish --full --dry-run # Preview content + ZH/EN descriptions",
  );
}

main().catch((error: unknown) => {
  console.error(error instanceof Error ? error.message : String(error));
  process.exitCode = 1;
});
