#!/usr/bin/env bash
# Run in an ephemeral checkout. Only this checkout's mod manifest is stamped.
set -euo pipefail

version="${1:?Missing mod version}"
archive="${2:?Missing archive suffix}"
output=dist/Sts2BalanceMod
pack="$output/Sts2BalanceMod.pck"

# A cached PCK could otherwise hide an export failure.
if [[ -e "$pack" ]]; then
  echo "Refusing to reuse a checkout with an existing $pack" >&2
  exit 1
fi

node .github/scripts/update-mod-version.js "$version"
# Use the checked-in API stubs and keep build-time dependency copies out of the game.
dotnet publish Sts2BalanceMod.csproj -c Release -p:ContinuousIntegrationBuild=true \
  -p:SkipGodotExport=true -p:Sts2DataDir= -p:ModsPath=.godot/ci-mods/

# Export from a clean resource project. This excludes build outputs, reference
# assets and workshop files from both the import scan and the PCK.
prepare_project() {
  project=$(mktemp -d .godot/ci-export.XXXXXXXX)
  cp -R Sts2BalanceMod Sts2BalanceMod.json project.godot export_presets.cfg "$project/"
  # The vanilla editor lacks the game's Spine extension. Preserve text scenes
  # so the game resolves those classes with its own runtime at load time.
  printf '\n[editor]\nexport/convert_text_resources_to_binary=false\n' >> "$project/project.godot"
}

prepare_project
echo "==> Checking pearl dive boards and payouts..."
"${GODOT_BIN:-./godot}" --headless --path "$project" --script "$PWD/docs/tests/events/pearl_dive.gd" --quit-after 10 \
  > dist/pearl-dive.log 2>&1 || { cat dist/pearl-dive.log; exit 1; }
cat dist/pearl-dive.log
grep -q '^PASS:' dist/pearl-dive.log

for attempt in 1 2; do
  log="dist/export-pack-$attempt.log"
  candidate="$PWD/$project.pck"
  status=0
  "${GODOT_BIN:-./godot}" --headless --path "$project" --export-pack Sts2BalanceMod "$candidate" > "$log" 2>&1 || status=$?
  cat "$log"
  if grep -Eq '^(SCRIPT |SHADER )?ERROR:' "$log"; then
    echo "Godot reported resource errors. See $log" >&2
    exit 1
  fi
  # Godot 4.5.1 can segfault during first import. Never reuse the partial
  # pack or import cache, and never retry ordinary validation failures.
  if (( status == 139 && attempt == 1 )); then
    echo "Godot crashed during import. Retrying once in a fresh project." >&2
    prepare_project
    continue
  fi
  if (( status != 0 )) || [[ ! -s "$candidate" ]]; then
    echo "Godot export failed (exit $status). See $log" >&2
    exit 1
  fi
  mv "$candidate" "$pack"
  break
done

bash .github/scripts/package-release.sh "$archive" "$version"
