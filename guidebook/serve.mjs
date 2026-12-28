// 로컬 미리보기 전용(127.0.0.1). node guidebook/serve.mjs [port]
import { createServer } from 'node:http';
import { readFile } from 'node:fs/promises';
import { join, dirname, basename, extname } from 'node:path';
import { fileURLToPath } from 'node:url';

const dist = join(dirname(fileURLToPath(import.meta.url)), 'dist');
const types = { '.html': 'text/html', '.css': 'text/css', '.js': 'text/javascript' };
const port = Number(process.argv[2] || 4173);
createServer(async (req, res) => {
  // 평평한 폴더이므로 파일 이름만 사용한다(경로 탈출 차단).
  const name = basename(new URL(req.url, 'http://localhost').pathname) || 'index.html';
  try {
    const body = await readFile(join(dist, name));
    res.writeHead(200, { 'content-type': `${types[extname(name)] || 'text/plain'}; charset=utf-8` });
    res.end(body);
  } catch {
    res.writeHead(404, { 'content-type': 'text/plain; charset=utf-8' });
    res.end('not found');
  }
}).listen(port, '127.0.0.1', () => console.log(`http://127.0.0.1:${port}`));
