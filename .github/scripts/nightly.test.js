const assert = require('node:assert/strict');
const { createHash } = require('node:crypto');
const { test } = require('node:test');
const nightlyVersion = require('./nightly-version');
const publish = require('./publish-nightly');

const sha = 'a'.repeat(40);
const old = 'b'.repeat(40);
const name = 'Sts2BalanceMod-nightly.zip';
const data = Buffer.from('test archive');
const digest = createHash('sha256').update(data).digest('hex');
const build = { sha, version: nightlyVersion('v0.5.8', sha, '23', '2'), data, digest };

test('verify sha256sum text and binary markers without accepting another file or payload', () => {
  assert.equal(publish.verifyChecksum(data, `${digest}  ${name}\n`), digest);
  assert.equal(publish.verifyChecksum(data, `${digest} *${name}\r\n`), digest);
  assert.throws(() => publish.verifyChecksum(Buffer.from('changed'), `${digest} *${name}`), /checksum/);
  assert.throws(() => publish.verifyChecksum(data, `${digest}  other.zip`), /checksum/);
  assert.throws(() => publish.verifyChecksum(data, `${digest} *${name}\nextra`), /checksum/);
});

// Exercise the writer without an authenticated client or any GitHub mutations.
function fixture({ existing = true, fail, corrupt, advance, head = sha } = {}) {
  const state = {
    head,
    tag: existing ? old : null,
    release: existing ? {
      id: 1, tag_name: 'nightly', prerelease: true, body: 'previous',
      assets: [{ id: 10, name, state: 'uploaded' }],
    } : null,
  };
  const missing = () => { throw Object.assign(new Error('not found'), { status: 404 }); };
  const repos = {
    async getReleaseByTag({ tag }) {
      assert.equal(tag, 'nightly');
      return { data: state.release ?? missing() };
    },
    async createRelease(params) {
      assert.equal(params.draft, true);
      assert.equal(params.prerelease, true);
      assert.equal(params.make_latest, 'false');
      state.release = { ...params, id: 2, assets: [] };
      return { data: state.release };
    },
    async uploadReleaseAsset(params) {
      if (existing) assert.equal(state.release.assets[0].name, name);
      if (fail === 'upload') throw new Error('upload failed');
      if (advance) state.head = old;
      const asset = {
        id: 20, name: params.name, state: 'uploaded',
        size: params.data.length, digest: corrupt ? 'bad' : 'sha256:' + digest,
      };
      state.release.assets.push(asset);
      return { data: asset };
    },
    async updateReleaseAsset({ asset_id, name: next }) {
      if (fail === 'rename' && asset_id === 20 && next === name) throw new Error('rename failed');
      assert.ok(!state.release.assets.some(a => a.name === next));
      state.release.assets.find(a => a.id === asset_id).name = next;
    },
    async updateRelease(params) {
      if (fail === 'release') throw new Error('release failed');
      state.tag ??= params.target_commitish;
      Object.assign(state.release, params);
    },
    async deleteReleaseAsset({ asset_id }) {
      state.release.assets = state.release.assets.filter(a => a.id !== asset_id);
    },
    async deleteRelease() {
      assert.ok(state.release.draft);
      state.release = null;
    },
  };
  const git = {
    async getRef({ ref }) {
      assert.ok(['heads/dev', 'tags/nightly'].includes(ref));
      const commit = ref === 'heads/dev' ? state.head : state.tag;
      return { data: { object: { type: 'commit', sha: commit ?? missing() } } };
    },
    async updateRef({ ref, sha: commit }) {
      assert.equal(ref, 'tags/nightly');
      if (fail === 'tag') throw new Error('tag failed');
      state.tag = commit;
    },
  };
  const client = {
    github: { rest: { repos, git } },
    context: { repo: { owner: 'example', repo: 'mod' }, serverUrl: 'https://github.test', runId: 11 },
    core: { info() {}, notice() {} },
  };
  return { client, state };
}

test('nightly is a distinct next-patch prerelease with the actual dev SHA', () => {
  assert.equal(build.version, 'v0.5.9-nightly.23.2.gaaaaaaaaaaaa');
  assert.equal(nightlyVersion('v1.2.19', old), 'v1.2.20-nightly.0.1.gbbbbbbbbbbbb');
  assert.throws(() => nightlyVersion('v1.2', sha));
  assert.throws(() => nightlyVersion('v1.2.3', 'main'));
  assert.throws(() => nightlyVersion('v1.2.3', sha, '1\ninvalid=2'));
});

for (const existing of [false, true]) {
  test(existing ? 'roll the same prerelease and tag forward' : 'first publish uses dev, never Latest', async () => {
    const { state, client } = fixture({ existing });
    await publish(client, build);
    assert.equal(state.tag, sha);
    assert.equal(state.release.tag_name, 'nightly');
    assert.equal(state.release.id, existing ? 1 : 2);
    assert.equal(state.release.draft, false);
    assert.equal(state.release.prerelease, true);
    assert.equal(state.release.make_latest, 'false');
    assert.deepEqual(state.release.assets.map(a => a.name), [name]);
    assert.ok(state.release.body.includes(sha) && state.release.body.includes(digest));
  });
}

for (const options of [
  { fail: 'upload' }, { fail: 'rename' }, { fail: 'tag' }, { fail: 'release' }, { corrupt: true },
  { existing: false, fail: 'upload' }, { existing: false, fail: 'release' },
]) {
  test('preserve previous download or discard failed draft ' + JSON.stringify(options), async () => {
    const { state, client } = fixture(options);
    const before = structuredClone(state);
    await assert.rejects(publish(client, build));
    assert.deepEqual(state, before);
  });
}

test('ignore stale builds before and during upload, including an old rerun', async () => {
  for (const options of [{ head: old }, { advance: true }, {}]) {
    const { state, client } = fixture(options);
    if (!Object.keys(options).length) state.release.body = 'v0.5.9-nightly.24.1.gbbbbbbbbbbbb';
    const before = structuredClone(state.release);
    await publish(client, build);
    assert.deepEqual(state.release, before);
    assert.equal(state.tag, old);
  }
});

test('do not overwrite a stable or immutable release or accept a mismatched version', async () => {
  for (const flags of [{ prerelease: false }, { immutable: true }, { draft: true }]) {
    const { client, state } = fixture();
    Object.assign(state.release, flags);
    await assert.rejects(publish(client, build), /mutable nightly/);
    assert.equal(state.tag, old);
  }
  await assert.rejects(publish(fixture().client, { ...build, sha: old }), /identify/);
});

test('refuse orphaned tags or releases without mutating them', async () => {
  for (const key of ['tag', 'release']) {
    const { client, state } = fixture();
    state[key] = null;
    const before = structuredClone(state);
    await assert.rejects(publish(client, build), /mutable nightly/);
    assert.deepEqual(state, before);
  }
});
