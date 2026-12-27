// Локальный запуск собранной версии без Flutter. Нужен только Node.js.
const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const root = path.join(__dirname, 'build', 'web');
const mime = {
  '.html': 'text/html; charset=utf-8', '.js': 'text/javascript',
  '.json': 'application/json', '.wasm': 'application/wasm',
  '.png': 'image/png', '.ttf': 'font/ttf', '.otf': 'font/otf'
};
const server = http.createServer((req, res) => {
  const name = req.url.split('?')[0];
  if (!/^\/[a-zA-Z0-9._/-]*$/.test(name) || name.includes('..')) {
    res.writeHead(400).end();
    return;
  }
  const file = path.join(root, name === '/' ? 'index.html' : name);
  fs.readFile(file, (err, data) => {
    if (err) return res.writeHead(404).end();
    res.writeHead(200, {'Content-Type': mime[path.extname(file)] || 'application/octet-stream'});
    res.end(data);
  });
});
server.listen(8755, '127.0.0.1', () => {
  console.log('http://127.0.0.1:8755/   |   Ctrl+C to stop');
});
