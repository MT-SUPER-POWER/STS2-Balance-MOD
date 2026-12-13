const { readFileSync } = require('node:fs');

// The game keeps the higher SemVer when the local mod and Workshop IDs match.
// Use the next patch's prerelease range so stable < nightly < next stable.
function nightlyVersion(base, sha, run = '0', attempt = '1') {
  const match = /^v?(\d+)\.(\d+)\.(\d+)$/.exec(base);
  if (!match || !/^[a-f0-9]{40}$/.test(sha) ||
      ![run, attempt].every(value => /^(0|[1-9]\d*)$/.test(value))) {
    throw new Error('Invalid base version, dev SHA or build number');
  }
  const [, major, minor, patch] = match;
  return `v${major}.${minor}.${Number(patch) + 1}-nightly.${run}.${attempt}.g${sha.slice(0, 12)}`;
}

module.exports = nightlyVersion;

if (require.main === module) {
  const { version } = JSON.parse(readFileSync('Sts2BalanceMod.json', 'utf8'));
  console.log(nightlyVersion(version, process.argv[2], process.env.GITHUB_RUN_NUMBER, process.env.GITHUB_RUN_ATTEMPT));
}
