// Offline check: no build, container, host policy changes or browser download.
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

const profile = JSON.parse(readFileSync(new URL('./chromium.json', import.meta.url), 'utf8'));
const additions = profile.syscalls.splice(-4);
// SHA-256 of JSON.stringify(parsed upstream profile) at the revision in README.md.
assert.equal(createHash('sha256').update(JSON.stringify(profile)).digest('hex'),
  '840fa11a410d9815df611cd20d3ab39b5c24025f358fac11e8a19687ed4e9803');
const user = 0x10000000, pid = 0x20000000, net = 0x40000000, sigchld = 17;
const expected = [
  ['clone', user | sigchld],
  ['clone', user | pid | net | sigchld],
  ['clone', pid | sigchld],
  ['unshare', user],
];
for (const [i, [name, value]] of expected.entries()) {
  const { comment, ...rule } = additions[i];
  assert.match(comment, /^Pi Browser: /);
  assert.deepEqual(rule, {
    names: [name], action: 'SCMP_ACT_ALLOW',
    args: [{ index: 0, value, op: 'SCMP_CMP_EQ' }],
    includes: { arches: ['amd64', 'arm64'] },
  });
}
function render(...files) {
  const args = [...files.flatMap(file => ['-f', file]), 'config', '--format', 'json'];
  const cli = process.argv[2] ? [process.argv[2]] : ['docker', 'compose'];
  return JSON.parse(execFileSync(cli[0], [...cli.slice(1), ...args], {
    cwd: fileURLToPath(new URL('../', import.meta.url)), encoding: 'utf8',
  }));
}
for (const base of ['compose.yaml', 'compose.registry.yaml']) {
  const original = render(base);
  assert.equal(original.services.roam.security_opt, undefined);
  original.services.roam.security_opt = ['no-new-privileges:true', 'seccomp=./security/chromium.json'];
  assert.deepEqual(render(base, 'compose.browser.override.yaml'), original);
  if (base === 'compose.yaml') assert.deepEqual(render('compose.browser.yaml'), original);
}
console.log('Browser profile and Compose variants verified.');
