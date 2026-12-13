const fs = require('fs');
const path = require('path');

function escapeRegex(value) {
  return value.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

function extractSection(lines, heading) {
  let capturing = false;
  const section = [];
  const escaped = escapeRegex(heading);
  const headerRegex = new RegExp(`^##\\s+\\[?v?${escaped}\\]?(?:\\s|$)`);

  for (const line of lines) {
    if (headerRegex.test(line)) {
      capturing = true;
      continue;
    } else if (capturing && /^##\s+/.test(line)) {
      break;
    }
    if (capturing) {
      section.push(line);
    }
  }

  return section.join('\n').trim();
}

/**
 * Extracts the release notes for a given tag/version from CHANGELOG.md.
 * For pre-release tags (e.g. v0.6.0-beta.1), falls back to the base version (v0.6.0)
 * and then to Unreleased when an exact pre-release heading is not present.
 * @param {{ context?: any, tagOverride?: string, changelogContent?: string }} options
 * @returns {string}
 */
module.exports = function ({ context, tagOverride, changelogContent } = {}) {
  let content = changelogContent;
  if (content === undefined) {
    const changelogPath = path.resolve(process.cwd(), 'CHANGELOG.md');
    if (!fs.existsSync(changelogPath)) {
      return '';
    }
    content = fs.readFileSync(changelogPath, 'utf8');
  }

  const tag = tagOverride || (context && context.ref ? context.ref.replace('refs/tags/', '') : '');
  const version = tag.replace(/^v/, '');
  if (!version) {
    return '';
  }

  const lines = content.split(/\r?\n/);
  const candidates = [version];
  const prereleaseMatch = /^(\d+\.\d+\.\d+)-/.exec(version);
  if (prereleaseMatch) {
    candidates.push(prereleaseMatch[1], 'Unreleased');
  }

  for (const candidate of candidates) {
    const notes = extractSection(lines, candidate);
    if (notes) {
      return notes;
    }
  }

  return '';
};

if (require.main === module) {
  const tag = process.argv[2] || '';
  const result = module.exports({ tagOverride: tag });
  process.stdout.write(result + '\n');
}
