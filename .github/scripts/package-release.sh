#!/usr/bin/env bash
set -euo pipefail

REF_NAME="${1:-}"
if [[ ! "$REF_NAME" =~ ^[a-zA-Z0-9][a-zA-Z0-9.+_-]*$ ]]; then
  echo "Error: missing or invalid archive suffix" >&2
  exit 1
fi

echo "==> Verifying build outputs..."
ls -la dist/Sts2BalanceMod

files=(Sts2BalanceMod.dll Sts2BalanceMod.json Sts2BalanceMod.pck)
for file in "${files[@]}"; do
  if [[ ! -s "dist/Sts2BalanceMod/$file" ]]; then
    echo "Error: Missing required build output: $file" >&2
    exit 1
  fi
done
node scripts/verify-release-pck.mjs dist/Sts2BalanceMod/Sts2BalanceMod.pck
if [[ -n "${2:-}" ]]; then
  node -e 'const manifest = require("./dist/Sts2BalanceMod/Sts2BalanceMod.json");
    if (manifest.id !== "Sts2BalanceMod" || manifest.version !== process.argv[1]) {
      throw new Error("Unexpected mod id or version in build output");
    }' "$2"
fi

echo "==> Compressing release archive..."
cd dist/Sts2BalanceMod
archive="Sts2BalanceMod-${REF_NAME}.zip"
if [[ -e "../$archive" ]]; then
  echo "Refusing to update an existing archive: $archive" >&2
  exit 1
fi
if command -v zip >/dev/null; then
  zip -q "../$archive" "${files[@]}"
elif [[ -x /c/Windows/System32/tar.exe ]]; then
  # Windows Git Bash has unzip but may lack Info-ZIP's zip command.
  /c/Windows/System32/tar.exe -a -cf "../$archive" "${files[@]}"
else
  echo "zip is required" >&2
  exit 1
fi
cd ..
unzip -tq "$archive"
sha256sum "$archive" > "$archive.sha256"

echo "==> Successfully packaged dist/$archive"
