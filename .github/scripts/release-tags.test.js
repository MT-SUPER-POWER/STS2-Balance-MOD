const assert = require('node:assert/strict');
const { test } = require('node:test');
const { isStableTag, isPrereleaseTag, assertTag } = require('./release-tags');
const extractChangelog = require('./extract-changelog');

test('isStableTag accepts only vX.Y.Z tags', () => {
  for (const tag of ['v0.6.0', 'v1.12.34']) {
    assert.equal(isStableTag(tag), true, tag);
  }
  for (const tag of ['v0.6.0-beta.1', 'v0.6.0-rc.1', '0.6.0', 'v0.6', 'nightly', '']) {
    assert.equal(isStableTag(tag), false, tag);
  }
});

test('isPrereleaseTag accepts only vX.Y.Z-<prerelease> tags', () => {
  for (const tag of ['v0.6.0-beta.1', 'v0.6.0-rc.1', 'v0.6.0-alpha-1', 'v0.6.0-dev.20261213']) {
    assert.equal(isPrereleaseTag(tag), true, tag);
  }
  for (const tag of [
    'v0.6.0',
    'v0.6.0-',
    'v0.6.0-.1',
    'v0.6.0-beta..1',
    'v0.6.0-beta.1.',
    'beta.1',
    'nightly',
    '',
  ]) {
    assert.equal(isPrereleaseTag(tag), false, tag);
  }
});

test('assertTag enforces stable and prerelease exclusivity', () => {
  assert.doesNotThrow(() => assertTag('stable', 'v0.6.0'));
  assert.doesNotThrow(() => assertTag('prerelease', 'v0.6.0-beta.1'));
  assert.throws(() => assertTag('stable', 'v0.6.0-beta.1'), /stable version tag/);
  assert.throws(() => assertTag('prerelease', 'v0.6.0'), /pre-release version tag/);
  assert.throws(() => assertTag('unknown', 'v0.6.0'), /Unknown tag kind/);

  for (const sample of ['v0.6.0', 'v0.6.0-beta.1', 'v0.6.0-rc.1', 'nightly', '']) {
    assert.equal(isStableTag(sample) && isPrereleaseTag(sample), false, sample);
  }
});

test('extractChangelog matches exact sections and handles prerelease fallbacks', () => {
  const sampleChangelog = [
    '# Changelog',
    '',
    '## [Unreleased]',
    '',
    '- Unreleased note',
    '',
    '## v0.6.0-beta.1',
    '',
    '- Exact beta note',
    '',
    '## v0.6.0',
    '',
    '- Stable 0.6.0 note',
    '',
  ].join('\n');

  assert.equal(
    extractChangelog({ tagOverride: 'v0.6.0', changelogContent: sampleChangelog }),
    '- Stable 0.6.0 note',
  );
  assert.equal(
    extractChangelog({ tagOverride: 'v0.6.0-beta.1', changelogContent: sampleChangelog }),
    '- Exact beta note',
  );
  assert.equal(
    extractChangelog({ tagOverride: 'v0.6.0-rc.1', changelogContent: sampleChangelog }),
    '- Stable 0.6.0 note',
  );
  assert.equal(
    extractChangelog({ tagOverride: 'v0.7.0-beta.1', changelogContent: sampleChangelog }),
    '- Unreleased note',
  );
  assert.equal(
    extractChangelog({
      tagOverride: 'v0.8.0-beta.1',
      changelogContent: '## v0.6.0\n\n- Older note\n',
    }),
    '',
  );
});
