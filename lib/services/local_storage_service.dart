import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart' show databaseFactorySqflitePlugin;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import '../models/pemeriksaan.dart';
import '../models/pengaturan.dart';

/// Implementasi SQLite lokal (sqflite) untuk aplikasi Android offline.
class LocalStorageService {
  LocalStorageService._();

  static const String _namaDatabase = 'jentikcare.db';
  static const int _versiDatabase = 4;
  static const String _tabelPemeriksaan = 'pemeriksaan';
  static const String _tabelPengaturan = 'pengaturan';
  static const String _tabelPengguna = 'pengguna';

  static Database? _db;
  static Future<Database>? _dbFuture;
  static String? _pathUji;

  static Future<void> init() async {
    if (kIsWeb) {
      databaseFactory = databaseFactoryFfiWeb;
    } else if (defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      final dir = await getApplicationSupportDirectory();
      await databaseFactory.setDatabasesPath(p.join(dir.path, 'databases'));
    } else {
      databaseFactory = databaseFactorySqflitePlugin;
    }
    await _database;
  }

  @visibleForTesting
  static Future<void> initForTest() async {
    await _db?.close();
    _db = null;
    _dbFuture = null;
    _pathUji = inMemoryDatabasePath;
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
    await _database;
  }

  static Future<Database> get _database => _dbFuture ??= _bukaDatabase();

  static Future<Database> _bukaDatabase() async {
    final String path;
    if (_pathUji != null) {
      path = _pathUji!;
    } else if (kIsWeb) {
      path = _namaDatabase;
    } else {
      path = p.join(await getDatabasesPath(), _namaDatabase);
    }

    final db = await openDatabase(
      path,
      version: _versiDatabase,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tabelPemeriksaan (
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
          )
        ''');
        await db.execute('''
          CREATE TABLE $_tabelPengaturan (
            id INTEGER PRIMARY KEY CHECK (id = 1),
            namaPetugas TEXT NOT NULL DEFAULT '',
            wilayahTugas TEXT NOT NULL DEFAULT '',
            temaGelap INTEGER NOT NULL DEFAULT 0,
            teleponPetugas TEXT NOT NULL DEFAULT '',
            fotoPetugas TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE $_tabelPengguna (
            nama TEXT PRIMARY KEY,
            email TEXT NOT NULL DEFAULT '',
            sandiHash TEXT NOT NULL,
            peran TEXT NOT NULL
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            'ALTER TABLE $_tabelPemeriksaan '
            "ADD COLUMN noTelepon TEXT NOT NULL DEFAULT ''",
          );
          await db.execute(
            'ALTER TABLE $_tabelPengaturan '
            "ADD COLUMN teleponPetugas TEXT NOT NULL DEFAULT ''",
          );
          await db.execute(
            'ALTER TABLE $_tabelPengaturan ADD COLUMN fotoPetugas TEXT',
          );
        }
        if (oldVersion < 3) {
          await db.execute(
            'ALTER TABLE $_tabelPemeriksaan ADD COLUMN latitude REAL',
          );
          await db.execute(
            'ALTER TABLE $_tabelPemeriksaan ADD COLUMN longitude REAL',
          );
        }
        if (oldVersion < 4) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS $_tabelPengguna (
              nama TEXT PRIMARY KEY,
              email TEXT NOT NULL DEFAULT '',
              sandiHash TEXT NOT NULL,
              peran TEXT NOT NULL
            )
          ''');
        }
      },
    );
    await _buatAdminBawaan(db);
    _db = db;
    return db;
  }

  static String _hashSandi(String sandi) =>
      sha256.convert(utf8.encode(sandi)).toString();

  static Future<void> _buatAdminBawaan(Database db) async {
    await db.insert(_tabelPengguna, {
      'nama': 'admin',
      'email': '',
      'sandiHash': _hashSandi('admin123'),
      'peran': 'admin',
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  static Future<Map<String, dynamic>?> loginPengguna({
    required String nama,
    required String sandi,
  }) async {
    final db = await _database;
    final rows = await db.query(
      _tabelPengguna,
      where: 'nama = ? AND sandiHash = ?',
      whereArgs: [nama.trim(), _hashSandi(sandi)],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Map<String, dynamic>.from(rows.first);
  }

  static Future<bool> daftarPengguna({
    required String nama,
    required String email,
    required String sandi,
    required String peran,
  }) async {
    final db = await _database;
    try {
      await db.insert(_tabelPengguna, {
        'nama': nama.trim(),
        'email': email.trim(),
        'sandiHash': _hashSandi(sandi),
        'peran': peran,
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  // ---------- Pemeriksaan ----------
  static Future<List<Pemeriksaan>> bacaSemuaPemeriksaan() async {
    final db = await _database;
    final rows = await db.query(
      _tabelPemeriksaan,
      orderBy: 'tanggal DESC, rowid DESC',
    );
    return rows
        .map((row) => Pemeriksaan.fromMap(Map<String, dynamic>.from(row)))
        .toList();
  }

  static Future<void> tambahPemeriksaan(Pemeriksaan p) async {
    final db = await _database;
    await db.insert(
      _tabelPemeriksaan,
      p.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<void> ubahPemeriksaan(Pemeriksaan p) async {
    final db = await _database;
    await db.update(
      _tabelPemeriksaan,
      p.toMap(),
      where: 'id = ?',
      whereArgs: [p.id],
    );
  }

  static Future<void> hapusPemeriksaan(String id) async {
    final db = await _database;
    await db.delete(_tabelPemeriksaan, where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Pengaturan ----------
  static Future<Pengaturan> bacaPengaturan() async {
    final db = await _database;
    final rows = await db.query(_tabelPengaturan, limit: 1);
    if (rows.isEmpty) {
      return const Pengaturan(
        namaPetugas: '',
        wilayahTugas: '',
        temaGelap: false,
        teleponPetugas: '',
        fotoPetugas: null,
      );
    }
    final row = rows.first;
    return Pengaturan(
      namaPetugas: row['namaPetugas'] as String? ?? '',
      wilayahTugas: row['wilayahTugas'] as String? ?? '',
      temaGelap: (row['temaGelap'] as int? ?? 0) != 0,
      teleponPetugas: row['teleponPetugas'] as String? ?? '',
      fotoPetugas: row['fotoPetugas'] as String?,
    );
  }

  static Future<void> simpanPengaturan(Pengaturan p) async {
    final db = await _database;
    await db.insert(_tabelPengaturan, {
      'id': 1,
      'namaPetugas': p.namaPetugas,
      'wilayahTugas': p.wilayahTugas,
      'temaGelap': p.temaGelap ? 1 : 0,
      'teleponPetugas': p.teleponPetugas,
      'fotoPetugas': p.fotoPetugas,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<void> simpanTemaGelap(bool nilai) async {
    final db = await _database;
    final jumlah = await db.update(
      _tabelPengaturan,
      {'temaGelap': nilai ? 1 : 0},
      where: 'id = ?',
      whereArgs: [1],
    );
    if (jumlah == 0) {
      await db.insert(_tabelPengaturan, {
        'id': 1,
        'namaPetugas': '',
        'wilayahTugas': '',
        'temaGelap': nilai ? 1 : 0,
        'teleponPetugas': '',
        'fotoPetugas': null,
      });
    }
  }

  static Future<void> tutup() async {
    await _db?.close();
    _db = null;
    _dbFuture = null;
  }
}
