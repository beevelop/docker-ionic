const assert = require('node:assert/strict');
const { once } = require('node:events');
const { mkdirSync, readFileSync, writeFileSync } = require('node:fs');
const { createServer } = require('node:http');
const { createRequire } = require('node:module');
const { join } = require('node:path');

const [, , npmRoot, workdir] = process.argv;
const fromIonic = createRequire(require.resolve(join(npmRoot, '@ionic/cli/package.json')));
const { tar, downloadArchive } = fromIonic('./lib/utils/archive');
const tarManifest = fromIonic.resolve('tar/package.json');
assert.equal(require(tarManifest).version, '8.1.2');

async function verifyDownload() {
  const source = mkdirSync(join(workdir, 'archive-source'), { recursive: true });
  const destination = mkdirSync(join(workdir, 'archive-output'), { recursive: true });
  const archive = join(workdir, 'example.tgz');
  const contents = 'Ionic archive smoke test\n';
  writeFileSync(join(source, 'example.txt'), contents);
  await tar.create({ cwd: source, file: archive, gzip: true }, ['example.txt']);

  const bytes = readFileSync(archive);
  const server = createServer((_, response) => {
    response.setHeader('Content-Length', bytes.length);
    response.end(bytes);
  });
  server.listen(0, '127.0.0.1');

  try {
    await once(server, 'listening');
    const request = fromIonic('superagent').get(`http://127.0.0.1:${server.address().port}/example.tgz`);
    await downloadArchive(request, destination, {});
    assert.equal(readFileSync(join(destination, 'example.txt'), 'utf8'), contents);
    console.log(`Ionic downloaded and unpacked an archive using tar 8.1.2 at ${tarManifest}`);
  } finally {
    server.close();
  }
}

verifyDownload().catch(error => {
  console.error(error);
  process.exitCode = 1;
});
