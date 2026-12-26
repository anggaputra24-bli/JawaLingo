// Menyajikan build/web-rilis untuk pratinjau di iPhone. `flutter run` mengirim berkasnya tanpa
// kompresi, sehingga lama terbuka lewat Wi-Fi. Jalankan dengan: npm run web
import { createServer } from 'node:http';
import { readFile } from 'node:fs/promises';
import { networkInterfaces } from 'node:os';
import { extname, join, normalize, sep } from 'node:path';
import { gzipSync } from 'node:zlib';

const root = normalize(join(import.meta.dirname, '../build/web-rilis'));
const port = Number(process.argv[2] ?? 8091);
const types = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.json': 'application/json',
  '.wasm': 'application/wasm',
  '.svg': 'image/svg+xml',
  '.png': 'image/png',
  '.ttf': 'font/ttf',
  '.otf': 'font/otf',
};
const zipped = new Map();

createServer(async (request, response) => {
  const started = Date.now();
  try {
    const path = decodeURIComponent(new URL(request.url, 'http://x').pathname);
    const file = normalize(join(root, path === '/' ? 'index.html' : path));
    if (!file.startsWith(root + sep)) throw new Error('di luar folder');
    if (!zipped.has(file)) zipped.set(file, gzipSync(await readFile(file)));
    const body = zipped.get(file);
    response.writeHead(200, {
      'Content-Type': types[extname(file)] ?? 'application/octet-stream',
      'Content-Encoding': 'gzip',
      'Content-Length': body.length,
      'Cache-Control': 'no-cache',
    });
    response.on('close', () => {
      const status = response.writableFinished ? 'terkirim' : 'TERPUTUS';
      console.log(`${request.socket.remoteAddress} ${path} ${body.length} B ${status} ${Date.now() - started} ms`);
    });
    response.end(body);
  } catch {
    response.writeHead(404).end();
    console.log(`404 ${request.url}`);
  }
}).listen(port, '0.0.0.0', () => {
  console.log('Buka salah satu alamat ini di Safari (biasanya yang berawalan 192.168):');
  for (const [name, addresses] of Object.entries(networkInterfaces())) {
    for (const { family, internal, address } of addresses) {
      if (family === 'IPv4' && !internal) console.log(`  http://${address}:${port}   (${name})`);
    }
  }
});
