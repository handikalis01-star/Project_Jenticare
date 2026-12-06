import { createServer } from 'node:http';
import { readFile } from 'node:fs/promises';
import { existsSync } from 'node:fs';
import { randomUUID } from 'node:crypto';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

import {
  DB_PATH,
  ValidationError,
  ambilPemeriksaan,
  bacaPengaturan,
  buatPemeriksaan,
  daftarPemeriksaan,
  daftarPengguna,
  daftarPenggunaSemua,
  hapusPemeriksaan,
  simpanPengaturan,
  ubahPemeriksaan,
  verifikasiPengguna,
} from './db.js';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const WEB_DIR = path.resolve(__dirname, '..', 'build', 'web');
const PORT = Number.parseInt(process.env.PORT || '3000', 10);
const BATAS_BODY = 25 * 1024 * 1024;

/** token -> { peran, nama } */
const sesi = new Map();

const TIPE_MIME = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.mjs': 'text/javascript; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.svg': 'image/svg+xml',
  '.ico': 'image/x-icon',
  '.wasm': 'application/wasm',
  '.ttf': 'font/ttf',
  '.otf': 'font/otf',
  '.woff': 'font/woff',
  '.woff2': 'font/woff2',
  '.map': 'application/json; charset=utf-8',
};

function cors(res) {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader(
    'Access-Control-Allow-Methods',
    'GET, POST, PUT, DELETE, OPTIONS',
  );
  res.setHeader(
    'Access-Control-Allow-Headers',
    'Content-Type, Authorization',
  );
}

function kirimJson(res, status, data) {
  cors(res);
  const body = JSON.stringify(data);
  res.writeHead(status, {
    'Content-Type': 'application/json; charset=utf-8',
    'Content-Length': Buffer.byteLength(body),
  });
  res.end(body);
}

function kirimError(res, status, pesan) {
  kirimJson(res, status, { error: pesan });
}

function bacaBody(req) {
  return new Promise((resolve, reject) => {
    const potongan = [];
    let panjang = 0;
    req.on('data', (chunk) => {
      panjang += chunk.length;
      if (panjang > BATAS_BODY) {
        reject(new ValidationError('Ukuran data terlalu besar (maks 25 MB)'));
        req.destroy();
        return;
      }
      potongan.push(chunk);
    });
    req.on('end', () => {
      if (potongan.length === 0) return resolve({});
      try {
        const teks = Buffer.concat(potongan).toString('utf8');
        resolve(teks ? JSON.parse(teks) : {});
      } catch {
        reject(new ValidationError('Body bukan JSON yang valid'));
      }
    });
    req.on('error', reject);
  });
}

function sesiDariHeader(req) {
  const header = req.headers['authorization'] || '';
  if (!header.startsWith('Bearer ')) return null;
  return sesi.get(header.slice(7)) ?? null;
}

function wajibMasuk(req, res) {
  const data = sesiDariHeader(req);
  if (!data) {
    kirimError(res, 401, 'Silakan masuk terlebih dahulu');
    return null;
  }
  return data;
}

function wajibAdmin(req, res) {
  const data = wajibMasuk(req, res);
  if (!data) return null;
  if (data.peran !== 'admin') {
    kirimError(res, 403, 'Hanya admin yang dapat mengubah atau menghapus data');
    return null;
  }
  return data;
}

async function tanganiApi(req, res, url) {
  const { pathname } = url;

  if (pathname === '/api/health' && req.method === 'GET') {
    return kirimJson(res, 200, { status: 'ok', database: DB_PATH });
  }

  if (pathname === '/api/register' && req.method === 'POST') {
    const body = await bacaBody(req);
    if (!body || typeof body !== 'object' || Array.isArray(body)) {
      throw new ValidationError('Body bukan objek JSON yang valid');
    }
    const pengguna = daftarPengguna(body);
    return kirimJson(res, 201, pengguna);
  }

  if (pathname === '/api/login' && req.method === 'POST') {
    const body = await bacaBody(req);
    const peran = String(body.peran || '');
    const nama = String(body.nama || '').trim();
    const sandi = String(body.sandi || '');
    if (peran !== 'admin' && peran !== 'petugas') {
      return kirimError(res, 400, 'Peran tidak valid');
    }
    if (!nama) return kirimError(res, 400, 'Username wajib diisi');
    if (!sandi) return kirimError(res, 400, 'Password wajib diisi');

    const pengguna = verifikasiPengguna({ nama, peran, sandi });
    if (!pengguna) {
      return kirimError(res, 401, 'Username atau password salah');
    }
    const token = randomUUID();
    sesi.set(token, { peran: pengguna.peran, nama: pengguna.nama });
    return kirimJson(res, 200, {
      token,
      peran: pengguna.peran,
      nama: pengguna.nama,
      email: pengguna.email ?? '',
    });
  }

  if (pathname === '/api/pengguna' && req.method === 'GET') {
    if (!wajibAdmin(req, res)) return;
    return kirimJson(res, 200, daftarPenggunaSemua());
  }

  if (pathname === '/api/logout' && req.method === 'POST') {
    const header = req.headers['authorization'] || '';
    if (header.startsWith('Bearer ')) sesi.delete(header.slice(7));
    return kirimJson(res, 200, { ok: true });
  }

  if (pathname === '/api/pengaturan') {
    if (req.method === 'GET') {
      return kirimJson(res, 200, bacaPengaturan());
    }
    if (req.method === 'PUT') {
      if (!wajibMasuk(req, res)) return;
      const body = await bacaBody(req);
      return kirimJson(res, 200, simpanPengaturan(body));
    }
    return kirimError(res, 405, 'Metode tidak diizinkan');
  }

  const cocok = pathname.match(/^\/api\/pemeriksaan(?:\/([^/]+))?$/);
  if (cocok) {
    const id = cocok[1] ? decodeURIComponent(cocok[1]) : null;

    if (!id) {
      if (req.method === 'GET') {
        if (!wajibMasuk(req, res)) return;
        return kirimJson(res, 200, daftarPemeriksaan());
      }
      if (req.method === 'POST') {
        if (!wajibMasuk(req, res)) return;
        const body = await bacaBody(req);
        if (!body.id) body.id = randomUUID();
        const row = buatPemeriksaan(body);
        return kirimJson(res, 201, row);
      }
      return kirimError(res, 405, 'Metode tidak diizinkan');
    }

    if (req.method === 'GET') {
      if (!wajibMasuk(req, res)) return;
      const row = ambilPemeriksaan(id);
      if (!row) return kirimError(res, 404, 'Data tidak ditemukan');
      return kirimJson(res, 200, row);
    }
    if (req.method === 'PUT') {
      if (!wajibAdmin(req, res)) return;
      const body = await bacaBody(req);
      const row = ubahPemeriksaan(id, body);
      if (!row) return kirimError(res, 404, 'Data tidak ditemukan');
      return kirimJson(res, 200, row);
    }
    if (req.method === 'DELETE') {
      if (!wajibAdmin(req, res)) return;
      if (!hapusPemeriksaan(id)) {
        return kirimError(res, 404, 'Data tidak ditemukan');
      }
      return kirimJson(res, 200, { ok: true });
    }
    return kirimError(res, 405, 'Metode tidak diizinkan');
  }

  return kirimError(res, 404, 'Endpoint tidak ditemukan');
}

async function sajikanStatis(req, res, url) {
  if (req.method !== 'GET' && req.method !== 'HEAD') {
    return kirimError(res, 405, 'Metode tidak diizinkan');
  }

  if (!existsSync(WEB_DIR)) {
    return kirimError(
      res,
      503,
      'Folder build/web belum ada. Jalankan "flutter build web" terlebih dahulu.',
    );
  }

  const relatif = decodeURIComponent(url.pathname).replace(/^\/+/, '');
  let filePath = path.resolve(WEB_DIR, relatif || 'index.html');

  const relDariWeb = path.relative(WEB_DIR, filePath);
  if (relDariWeb.startsWith('..') || path.isAbsolute(relDariWeb)) {
    return kirimError(res, 403, 'Akses ditolak');
  }

  if (!existsSync(filePath) || relatif === '') {
    filePath = path.join(WEB_DIR, 'index.html');
  }

  try {
    const isi = await readFile(filePath);
    cors(res);
    res.writeHead(200, {
      'Content-Type':
        TIPE_MIME[path.extname(filePath).toLowerCase()] ||
        'application/octet-stream',
      'Content-Length': isi.length,
      'Cache-Control': filePath.endsWith('index.html')
        ? 'no-cache'
        : 'public, max-age=3600',
    });
    if (req.method === 'HEAD') return res.end();
    res.end(isi);
  } catch {
    kirimError(res, 404, 'File tidak ditemukan');
  }
}

const server = createServer(async (req, res) => {
  const url = new URL(req.url || '/', `http://${req.headers.host || 'localhost'}`);

  if (req.method === 'OPTIONS') {
    cors(res);
    res.writeHead(204);
    return res.end();
  }

  try {
    if (url.pathname.startsWith('/api/')) {
      await tanganiApi(req, res, url);
    } else {
      await sajikanStatis(req, res, url);
    }
  } catch (err) {
    if (err instanceof ValidationError) {
      return kirimError(res, 400, err.message);
    }
    if (
      err &&
      typeof err === 'object' &&
      (String(err.code || '').startsWith('SQLITE_CONSTRAINT') ||
        /constraint failed/i.test(String(err.message || '')))
    ) {
      return kirimError(
        res,
        409,
        'Data sudah ada atau melanggar aturan unik',
      );
    }
    console.error('[server]', err);
    if (!res.headersSent) kirimError(res, 500, 'Terjadi kesalahan server');
  }
});

server.listen(PORT, () => {
  console.log(`JentikCare API berjalan di http://localhost:${PORT}`);
  console.log(`Database SQLite: ${DB_PATH}`);
  console.log(`Web (build/web): ${existsSync(WEB_DIR) ? 'siap' : 'belum dibangun'}`);
});
