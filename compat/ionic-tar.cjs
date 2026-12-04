const assert = require('node:assert/strict');
const { readFileSync, writeFileSync } = require('node:fs');
const { join } = require('node:path');

const cliRoot = join(process.cwd(), 'node_modules/@ionic/cli');
assert.equal(require(join(cliRoot, 'package.json')).version, '7.2.1');

function replaceSource(source, before, after) {
  const parts = source.split(before);
  assert.equal(parts.length, 2, `Ionic CLI source changed near ${before.split('\n')[0]}`);
  return parts.join(after);
}

const archiveFile = join(cliRoot, 'lib/utils/archive.js');
const archive = replaceSource(readFileSync(archiveFile, 'utf8'), 'exports.tar = tar;', `exports.tar = tar;

// Tar 8 extracts from a file or input iterable. Spool the existing HTTP
// download to a private file before calling the file-based API.
const { createWriteStream } = require('node:fs');
const { mkdtemp, rm } = require('node:fs/promises');
const { tmpdir } = require('node:os');
const { join } = require('node:path');
const { finished } = require('node:stream/promises');
const { download } = require('./http');

exports.downloadArchive = async function (request, cwd, options) {
    const directory = await mkdtemp(join(tmpdir(), 'ionic-archive-'));
    const file = join(directory, 'download.tgz');
    const output = createWriteStream(file, { flags: 'wx' });
    const written = finished(output);
    try {
        await Promise.all([download(request, output, options), written]);
        await tar.extract({ cwd, file });
    } finally {
        output.destroy();
        await written.catch(() => {});
        await rm(directory, { recursive: true, force: true });
    }
};`);
writeFileSync(archiveFile, archive);

for (const [file, directory] of [
  ['commands/start.js', 'projectDir'],
  ['lib/integrations/cordova/index.js', 'tmpdir'],
]) {
  const path = join(cliRoot, file);
  let source = readFileSync(path, 'utf8');
  source = replaceSource(source, 'const { createRequest, download }', 'const { createRequest }');
  source = replaceSource(source, 'const { tar }', 'const { downloadArchive }');
  source = replaceSource(source, `        const ws = tar.extract({ cwd: ${directory} });\n`, '');
  source = replaceSource(source, 'await download(req, ws,', `await downloadArchive(req, ${directory},`);
  writeFileSync(path, source);
}
