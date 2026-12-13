const STABLE_TAG_RE = /^v\d+\.\d+\.\d+$/;
const PRERELEASE_TAG_RE = /^v\d+\.\d+\.\d+-[0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*$/;

function isStableTag(tag) {
  return typeof tag === 'string' && STABLE_TAG_RE.test(tag);
}

function isPrereleaseTag(tag) {
  return typeof tag === 'string' && PRERELEASE_TAG_RE.test(tag);
}

function assertTag(kind, tag) {
  if (kind === 'stable') {
    if (!isStableTag(tag)) {
      throw new Error(
        `Expected a stable version tag (e.g. v0.6.0), got "${tag}". Use the Prerelease workflow for pre-release tags like v0.6.0-beta.1.`,
      );
    }
    return;
  }
  if (kind === 'prerelease') {
    if (!isPrereleaseTag(tag)) {
      throw new Error(
        `Expected a pre-release version tag (e.g. v0.6.0-beta.1 or v0.6.0-rc.1), got "${tag}". Use the Release workflow for stable tags.`,
      );
    }
    return;
  }
  throw new Error(`Unknown tag kind "${kind}". Expected "stable" or "prerelease".`);
}

module.exports = {
  isStableTag,
  isPrereleaseTag,
  assertTag,
};

if (require.main === module) {
  const [, , kind, tag = ''] = process.argv;
  try {
    assertTag(kind, tag);
  } catch (error) {
    console.error(error.message);
    process.exit(1);
  }
}
