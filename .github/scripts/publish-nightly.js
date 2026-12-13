const { createHash } = require('node:crypto');
const { readFileSync } = require('node:fs');

const tag = 'nightly';
const name = 'Sts2BalanceMod-nightly.zip';

async function optional(request) {
  try {
    return (await request).data;
  } catch (error) {
    if (error.status !== 404) throw error;
    return null;
  }
}

function verifyChecksum(data, checksum) {
  const digest = createHash('sha256').update(data).digest('hex');
  // sha256sum uses a space for text mode and '*' for binary mode (Git Bash).
  if (!data.length || ![`${digest}  ${name}`, `${digest} *${name}`].includes(checksum.trimEnd())) {
    throw new Error('Nightly artifact checksum mismatch');
  }
  return digest;
}

function readBuild() {
  const data = readFileSync(`dist/${name}`);
  const digest = verifyChecksum(data, readFileSync(`dist/${name}.sha256`, 'utf8'));
  return { data, digest, sha: process.env.DEV_SHA, version: process.env.NIGHTLY_VERSION };
}

async function publishNightly({ github, context, core }, build = readBuild()) {
  const { sha, version, data, digest } = build;
  const id = /^v\d+\.\d+\.\d+-nightly\.(\d+)\.(\d+)\.g([0-9a-f]{12})$/.exec(version);
  if (!id || !/^[0-9a-f]{40}$/.test(sha) || id[3] !== sha.slice(0, 12)) {
    throw new Error('Nightly version does not identify the dev commit');
  }

  const repo = context.repo;
  const { repos, git } = github.rest;
  const current = async () => (await git.getRef({ ...repo, ref: 'heads/dev' })).data.object.sha;
  if (await current() !== sha) return core.notice('The dev branch has advanced. Skipping this build.');

  const release = await optional(repos.getReleaseByTag({ ...repo, tag }));
  const ref = await optional(git.getRef({ ...repo, ref: 'tags/nightly' }));
  if ((release && (!release.prerelease || release.immutable || release.draft)) ||
      !!ref !== !!release || (ref && ref.object.type !== 'commit')) {
    throw new Error('Expected a mutable nightly prerelease with a lightweight tag or an unused tag');
  }
  const last = release?.body?.match(/-nightly\.(\d+)\.(\d+)\.g/);
  if (last && (+last[1] > +id[1] || (+last[1] === +id[1] && +last[2] > +id[2]))) {
    return core.notice('A newer Nightly run has already been published.');
  }

  const url = `${context.serverUrl}/${repo.owner}/${repo.repo}`;
  const metadata = {
    tag_name: tag,
    target_commitish: sha,
    name: 'Sts2BalanceMod Nightly',
    prerelease: true,
    make_latest: 'false',
    body: [
      '自动构建的测试版。每次更新 dev 都会替换本页的同名 ZIP。',
      '',
      `- 版本 \`${version}\``,
      `- [dev 提交 ${id[3]}](${url}/commit/${sha}) · [构建记录](${url}/actions/runs/${context.runId})`,
      `- SHA-256 \`${digest}\``,
      '',
      '下载下面的 Sts2BalanceMod-nightly.zip，将三个文件解压到游戏的 mods/Sts2BalanceMod/，并安装 STS2-RitsuLib。联机时请使用相同的包。',
    ].join('\n'),
  };

  const previous = release?.assets.find(asset => asset.name === name);
  const target = release ?? (await repos.createRelease({ ...repo, ...metadata, draft: true })).data;
  const release_id = target.id;
  const rename = (asset_id, filename) => repos.updateReleaseAsset({ ...repo, asset_id, name: filename });
  const remove = asset_id => repos.deleteReleaseAsset({ ...repo, asset_id });
  const moveTag = commit => git.updateRef({ ...repo, ref: 'tags/nightly', sha: commit, force: true });
  let candidate;
  let displaced = false;
  let moved = false;
  let published = false;
  try {
    // Keep the old download available throughout the upload and integrity check.
    candidate = (await repos.uploadReleaseAsset({
      ...repo, release_id,
      name: previous ? `candidate-${id[1]}-${id[2]}.zip` : name,
      headers: { 'content-type': 'application/zip', 'content-length': data.length },
      data,
    })).data;
    if (candidate.state !== 'uploaded' || candidate.size !== data.length ||
        (candidate.digest && candidate.digest !== `sha256:${digest}`)) {
      throw new Error('GitHub did not receive the complete Nightly ZIP');
    }
    if (await current() !== sha) return core.notice('The dev branch changed during upload.');

    if (previous) {
      await rename(previous.id, `previous-${previous.id}.zip`);
      displaced = true;
      await rename(candidate.id, name);
    }
    // target_commitish alone does not move an existing Git tag.
    if (ref && ref.object.sha !== sha) {
      await moveTag(sha);
      moved = true;
    }
    await repos.updateRelease({ ...repo, release_id, ...metadata, draft: false });
    published = true;
  } finally {
    if (!published) {
      if (candidate) await remove(candidate.id);
      if (displaced) await rename(previous.id, name);
      if (moved) await moveTag(ref.object.sha);
      if (!release) await repos.deleteRelease({ ...repo, release_id });
    }
  }

  if (previous) await remove(previous.id);
  core.info(`Nightly ${version}: ${url}/releases/download/${tag}/${name}`);
}

module.exports = publishNightly;
module.exports.verifyChecksum = verifyChecksum;
