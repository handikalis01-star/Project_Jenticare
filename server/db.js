import { mkdirSync } from 'node:fs';
import { randomBytes, randomUUID, scryptSync, timingSafeEqual } from 'node:crypto';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { DatabaseSync } from 'node:sqlite';

const __dirname = path.dirname(fileURLToPath(import.meta.url));

const DATA_DIR = process.env.DATA_DIR || path.join(__dirname, 'data');
mkdirSync(DATA_DIR, { recursive: true });

export const DB_PATH =
  process.env.DB_PATH || path.join(DATA_DIR, 'jentikcare.db');

const db = new DatabaseSync(DB_PATH);

db.exec(`
  PRAGMA journal_mode = WAL;

  CREATE TABLE IF NOT EXISTS pemeriksaan (
    id TEXT PRIMARY KEY,
    tanggal TEXT NOT NULL,
    namaKepalaKeluarga TEXT NOT NULL,
    alamat TEXT NOT NULL,
    rt TEXT NOT NULL,
    jumlahPenampunganDiperiksa INTEGER NOT NULL DEFAULT 0,
    jumlahPositifJentik INTEGER NOT NULL DEFAULT 0,
    jenisPenampunganPositif TEXT NOT NULL DEFAULT '',
    tindakan TEXT NOT NULL DEFAULT '',
    catatan TEXT NOT NULL DEFAULT '',
    fotoWadah TEXT,
    noTelepon TEXT NOT NULL DEFAULT '',
    latitude REAL,
    longitude REAL
  );

  CREATE TABLE IF NOT EXISTS pengguna (
    id TEXT PRIMARY KEY,
    nama TEXT NOT NULL,
    email TEXT NOT NULL DEFAULT '',
    peran TEXT NOT NULL CHECK (peran IN ('admin', 'petugas')),
    sandi_hash TEXT NOT NULL,
    sandi_salt TEXT NOT NULL,
    dibuat TEXT NOT NULL
  );

  CREATE UNIQUE INDEX IF NOT EXISTS idx_pengguna_nama_peran
    ON pengguna (lower(nama), peran);

  CREATE TABLE IF NOT EXISTS pengaturan (
    id INTEGER PRIMARY KEY CHECK (id = 1),
    namaPetugas TEXT NOT NULL DEFAULT '',
    wilayahTugas TEXT NOT NULL DEFAULT '',
    temaGelap INTEGER NOT NULL DEFAULT 0,
    teleponPetugas TEXT NOT NULL DEFAULT '',
    fotoPetugas TEXT
  );
`);

// Migrasi ringan untuk database lama yang belum memiliki kolom GPS.
function pastikanKolom(tabel, kolom, definisi) {
  const info = db.prepare(`PRAGMA table_info(${tabel})`).all();
  if (!info.some((k) => k.name === kolom)) {
    db.exec(`ALTER TABLE ${tabel} ADD COLUMN ${kolom} ${definisi}`);
  }
}

pastikanKolom('pemeriksaan', 'latitude', 'REAL');
pastikanKolom('pemeriksaan', 'longitude', 'REAL');
pastikanKolom('pengguna', 'email', "TEXT NOT NULL DEFAULT ''");

// Email harus unik bila diisi (admin bawaan boleh tanpa email).
db.exec(`
  CREATE UNIQUE INDEX IF NOT EXISTS idx_pengguna_email
    ON pengguna (lower(email)) WHERE email <> '';
`);

const stmt = {
  list: db.prepare(
    'SELECT * FROM pemeriksaan ORDER BY tanggal DESC, rowid DESC',
  ),
  get: db.prepare('SELECT * FROM pemeriksaan WHERE id = ?'),
  insert: db.prepare(`
    INSERT INTO pemeriksaan (
      id, tanggal, namaKepalaKeluarga, alamat, rt,
      jumlahPenampunganDiperiksa, jumlahPositifJentik,
      jenisPenampunganPositif, tindakan, catatan, fotoWadah, noTelepon,
      latitude, longitude
    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ON CONFLICT(id) DO UPDATE SET
      tanggal = excluded.tanggal,
      namaKepalaKeluarga = excluded.namaKepalaKeluarga,
      alamat = excluded.alamat,
      rt = excluded.rt,
      jumlahPenampunganDiperiksa = excluded.jumlahPenampunganDiperiksa,
      jumlahPositifJentik = excluded.jumlahPositifJentik,
      jenisPenampunganPositif = excluded.jenisPenampunganPositif,
      tindakan = excluded.tindakan,
      catatan = excluded.catatan,
      fotoWadah = excluded.fotoWadah,
      noTelepon = excluded.noTelepon,
      latitude = excluded.latitude,
      longitude = excluded.longitude
  `),
  update: db.prepare(`
    UPDATE pemeriksaan SET
      tanggal = ?, namaKepalaKeluarga = ?, alamat = ?, rt = ?,
      jumlahPenampunganDiperiksa = ?, jumlahPositifJentik = ?,
      jenisPenampunganPositif = ?, tindakan = ?, catatan = ?,
      fotoWadah = ?, noTelepon = ?, latitude = ?, longitude = ?
    WHERE id = ?
  `),
  delete: db.prepare('DELETE FROM pemeriksaan WHERE id = ?'),
  listPengguna: db.prepare(
    'SELECT id, nama, email, peran, dibuat FROM pengguna ORDER BY dibuat ASC',
  ),
  cariPengguna: db.prepare(
    'SELECT * FROM pengguna WHERE lower(nama) = lower(?) AND peran = ?',
  ),
  cariPenggunaEmail: db.prepare(
    "SELECT * FROM pengguna WHERE lower(email) = lower(?) AND email <> '' AND peran = ?",
  ),
  cariEmail: db.prepare(
    "SELECT id, nama, peran FROM pengguna WHERE lower(email) = lower(?) AND email <> ''",
  ),
  insertPengguna: db.prepare(`
    INSERT INTO pengguna (id, nama, email, peran, sandi_hash, sandi_salt, dibuat)
    VALUES (?, ?, ?, ?, ?, ?, ?)
  `),
  getPengaturan: db.prepare('SELECT * FROM pengaturan WHERE id = 1'),
  upsertPengaturan: db.prepare(`
    INSERT INTO pengaturan (
      id, namaPetugas, wilayahTugas, temaGelap, teleponPetugas, fotoPetugas
    ) VALUES (1, ?, ?, ?, ?, ?)
    ON CONFLICT(id) DO UPDATE SET
      namaPetugas = excluded.namaPetugas,
      wilayahTugas = excluded.wilayahTugas,
      temaGelap = excluded.temaGelap,
      teleponPetugas = excluded.teleponPetugas,
      fotoPetugas = excluded.fotoPetugas
  `),
};

function angka(nilai, bawaan = 0) {
  const n = Number.parseInt(nilai, 10);
  return Number.isFinite(n) ? n : bawaan;
}

function teks(nilai, bawaan = '') {
  return nilai === undefined || nilai === null ? bawaan : String(nilai);
}

function koordinat(nilai) {
  if (nilai === undefined || nilai === null || nilai === '') return null;
  const n = Number(nilai);
  return Number.isFinite(n) ? n : null;
}

function hashSandi(sandi, salt) {
  const garam = salt || randomBytes(16).toString('hex');
  const hash = scryptSync(String(sandi), garam, 64).toString('hex');
  return { hash, salt: garam };
}

function tanpaSandi(row) {
  if (!row) return null;
  const { sandi_hash, sandi_salt, ...aman } = row;
  return aman;
}

export function daftarPemeriksaan() {
  return stmt.list.all();
}

export function ambilPemeriksaan(id) {
  return stmt.get.get(id);
}

export function buatPemeriksaan(data) {
  const row = normalisasi(data);
  stmt.insert.run(
    row.id,
    row.tanggal,
    row.namaKepalaKeluarga,
    row.alamat,
    row.rt,
    row.jumlahPenampunganDiperiksa,
    row.jumlahPositifJentik,
    row.jenisPenampunganPositif,
    row.tindakan,
    row.catatan,
    row.fotoWadah,
    row.noTelepon,
    row.latitude,
    row.longitude,
  );
  return ambilPemeriksaan(row.id);
}

export function ubahPemeriksaan(id, data) {
  const row = normalisasi({ ...data, id });
  const hasil = stmt.update.run(
    row.tanggal,
    row.namaKepalaKeluarga,
    row.alamat,
    row.rt,
    row.jumlahPenampunganDiperiksa,
    row.jumlahPositifJentik,
    row.jenisPenampunganPositif,
    row.tindakan,
    row.catatan,
    row.fotoWadah,
    row.noTelepon,
    row.latitude,
    row.longitude,
    id,
  );
  if (hasil.changes === 0) return null;
  return ambilPemeriksaan(id);
}

export function hapusPemeriksaan(id) {
  const hasil = stmt.delete.run(id);
  return hasil.changes > 0;
}

// ---------- Akun pengguna (admin & petugas) ----------

export function daftarPenggunaSemua() {
  return stmt.listPengguna.all();
}

export function cariPengguna(nama, peran) {
  return tanpaSandi(stmt.cariPengguna.get(nama, peran));
}

export function daftarPengguna(data) {
  const nama = teks(data.nama).trim();
  const peran = teks(data.peran).trim();
  const sandi = teks(data.sandi);
  const email = teks(data.email).trim();

  if (peran !== 'admin' && peran !== 'petugas') {
    throw new ValidationError('Peran tidak valid');
  }
  if (!nama) throw new ValidationError('Username wajib diisi');
  if (email && !emailValid(email)) {
    throw new ValidationError('Format email tidak valid');
  }
  if (sandi.length < 6) {
    throw new ValidationError('Password minimal 6 karakter');
  }
  if (stmt.cariPengguna.get(nama, peran)) {
    throw new ValidationError(
      `Akun ${peran} dengan username "${nama}" sudah terdaftar`,
    );
  }
  const emailDipakai = email ? stmt.cariEmail.get(email) : null;
  if (emailDipakai) {
    throw new ValidationError(
      `Email "${email}" sudah dipakai akun ${emailDipakai.peran} lain`,
    );
  }

  const { hash, salt } = hashSandi(sandi);
  const id = randomUUID();
  stmt.insertPengguna.run(
    id,
    nama,
    email,
    peran,
    hash,
    salt,
    new Date().toISOString(),
  );
  return cariPengguna(nama, peran);
}

export function verifikasiPengguna({ nama, peran, sandi }) {
  const identitas = teks(nama).trim();
  const peranBersih = teks(peran).trim();
  const row =
    stmt.cariPengguna.get(identitas, peranBersih) ??
    stmt.cariPenggunaEmail.get(identitas, peranBersih);
  if (!row) return null;

  const hasil = scryptSync(String(sandi ?? ''), row.sandi_salt, 64);
  const tersimpan = Buffer.from(row.sandi_hash, 'hex');
  if (
    hasil.length !== tersimpan.length ||
    !timingSafeEqual(hasil, tersimpan)
  ) {
    return null;
  }
  return {
    id: row.id,
    nama: row.nama,
    email: row.email ?? '',
    peran: row.peran,
  };
}

function emailValid(email) {
  return /^[\w.+-]+@[\w-]+(\.[\w-]+)+$/.test(email);
}

/** Pastikan akun admin bawaan tersedia agar sistem dapat dipakai pertama kali. */
export function pastikanAdminBawaan() {
  if (stmt.cariPengguna.get('admin', 'admin')) return;
  daftarPengguna({
    nama: 'admin',
    peran: 'admin',
    sandi: process.env.ADMIN_PASSWORD || 'admin123',
  });
}

export function bacaPengaturan() {
  return (
    stmt.getPengaturan.get() ?? {
      id: 1,
      namaPetugas: '',
      wilayahTugas: '',
      temaGelap: 0,
      teleponPetugas: '',
      fotoPetugas: null,
    }
  );
}

export function simpanPengaturan(data) {
  stmt.upsertPengaturan.run(
    teks(data.namaPetugas),
    teks(data.wilayahTugas),
    data.temaGelap ? 1 : 0,
    teks(data.teleponPetugas),
    data.fotoPetugas ?? null,
  );
  return bacaPengaturan();
}

function normalisasi(data) {
  const nama = teks(data.namaKepalaKeluarga).trim();
  const alamat = teks(data.alamat).trim();
  const rt = teks(data.rt).trim();
  const id = teks(data.id, '').trim();

  if (!id) throw new ValidationError('id wajib diisi');
  if (!nama) throw new ValidationError('Nama kepala keluarga wajib diisi');
  if (!alamat) throw new ValidationError('Alamat wajib diisi');
  if (!rt) throw new ValidationError('RT wajib diisi');

  const diperiksa = Math.max(0, angka(data.jumlahPenampunganDiperiksa));
  const positif = Math.max(0, angka(data.jumlahPositifJentik));
  if (positif > diperiksa) {
    throw new ValidationError('Positif jentik tidak boleh melebihi diperiksa');
  }

  const tanggalMentah = teks(data.tanggal);
  const tanggal = tanggalMentah
    ? new Date(tanggalMentah).toISOString()
    : new Date().toISOString();

  return {
    id,
    tanggal,
    namaKepalaKeluarga: nama,
    alamat,
    rt,
    jumlahPenampunganDiperiksa: diperiksa,
    jumlahPositifJentik: positif,
    jenisPenampunganPositif: teks(data.jenisPenampunganPositif),
    tindakan: teks(data.tindakan),
    catatan: teks(data.catatan),
    fotoWadah: data.fotoWadah ?? null,
    noTelepon: teks(data.noTelepon),
    latitude: koordinat(data.latitude),
    longitude: koordinat(data.longitude),
  };
}

export class ValidationError extends Error {}

// Buat akun admin bawaan saat database pertama kali dipakai.
pastikanAdminBawaan();

export function tutupDatabase() {
  db.close();
}
