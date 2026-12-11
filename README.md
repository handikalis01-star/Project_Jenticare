<div align="center">

<img src="docs/banner.svg" alt="JentikCare" width="100%"/>

# JentikCare

**Sistem pencatatan pemeriksaan jentik nyamuk untuk kader kesehatan.**
Catat, pantau, dan rekap hasil pemeriksaan jentik dalam satu aplikasi yang ringan.

<br/>

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=flat-square&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.13-0175C2?style=flat-square&logo=dart&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-Database-003B57?style=flat-square&logo=sqlite&logoColor=white)
![Android](https://img.shields.io/badge/Android-APK-3DDC84?style=flat-square&logo=android&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-16A34A?style=flat-square&logo=opensourceinitiative&logoColor=white)

</div>

---

## Tentang

**JentikCare** adalah aplikasi pencatatan Pemberantasan Sarang Nyamuk (PSN) yang membantu kader memeriksa penampungan air, mencatat temuan jentik, menyimpan foto wadah, hingga memantau Angka Bebas Jentik (ABJ) per wilayah.

Aplikasi dibangun **100% dengan Flutter** dan menyimpan seluruh data langsung di **SQLite perangkat**. Tidak ada backend, server Node.js, atau API eksternal yang perlu dijalankan. Aplikasi dapat dipasang dan digunakan langsung di HP Android tanpa koneksi internet.

## Fitur Utama

| Fitur | Deskripsi |
| --- | --- |
| Pencatatan pemeriksaan | Identitas warga dipilih dari Data Warga, lalu input jumlah penampungan dan temuan jentik |
| Data warga | Data kependudukan dengan NIK, foto profil, dan foto KTP (kamera atau unggah berkas) |
| Foto wadah | Lampirkan foto penampungan air langsung dari kamera atau galeri |
| Lokasi GPS | Simpan koordinat lokasi pemeriksaan dan tampilkan di peta |
| Dashboard & rekap | Statistik total pemeriksaan, kasus positif, dan nilai ABJ |
| Pencarian & filter | Cari berdasarkan nama kepala keluarga, status, atau RT |
| Multi-peran | Admin (CRUD penuh + akun kontrol) dan Petugas (tambah & lihat data) |
| Akun kontrol | Admin menambah/menghapus akun petugas dan mengatur password petugas |
| Pengaturan | Profil petugas, wilayah tugas, nomor telepon, dan tema gelap |
| Asisten chatbot | Bantuan informasi seputar PSN di dalam aplikasi (offline) |
| Akun lokal | Login tersimpan di SQLite perangkat |

## Teknologi

<div align="center">

| Lapisan | Teknologi |
| --- | --- |
| Aplikasi | Flutter, Material 3, `flutter_map`, `geolocator`, `image_picker` |
| Database | SQLite lokal (`sqflite`, in-memory FFI untuk pengujian) |
| Autentikasi | Akun lokal + hash password SHA-256 |
| Jaringan | Tidak ada backend; hanya peta online opsional |

</div>

## Struktur Proyek

```text
Project_Jenticare/
├── lib/                  # Kode aplikasi Flutter
│   ├── models/           # Model data (Pemeriksaan, Pengaturan)
│   ├── pages/            # Halaman login, dashboard, form, rekap, detail
│   ├── services/         # SQLite lokal, auth, lokasi, foto
│   ├── theme/            # Tema terang & gelap
│   ├── widgets/          # Komponen UI, chatbot, app shell
│   └── main.dart         # Entry point aplikasi
├── test/                 # Unit & widget test
├── android/ ios/ macos/ linux/ windows/ web/
├── docs/                 # Banner & logo untuk dokumentasi
└── pubspec.yaml
```

## Menjalankan Aplikasi

### Prasyarat

- [Flutter](https://docs.flutter.dev/get-started/install) (Dart `>= 3.13.5`)
- Android SDK (untuk menjalankan di HP/emulator Android)

### 1. Ambil dependensi

```bash
flutter pub get
```

### 2. Jalankan di HP Android

Aktifkan **USB debugging** pada HP, sambungkan ke komputer, lalu:

```bash
flutter devices
flutter run -d android
```

Aplikasi langsung berjalan di HP dan membuat database SQLite di penyimpanan internal aplikasi. Tidak perlu menyalakan server atau `npm start`.

### 3. Build APK

```bash
flutter build apk --release
```

APK berada di:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Salin APK ke HP Android, buka berkas tersebut, lalu izinkan pemasangan aplikasi dari sumber tidak dikenal jika diminta.

### Pratinjau web (opsional)

```bash
flutter run -d chrome
```

Versi web juga memakai SQLite lokal (WASM) sehingga tetap tanpa backend.

## Penyimpanan Data

- Database: `jentikcare.db` di direktori database internal aplikasi (Android).
- Tabel: `pemeriksaan`, `warga`, `pengaturan`, dan `pengguna`.
- Foto wadah, foto profil, dan foto KTP disimpan sebagai data URI (base64) di dalam database.
- Data berada di perangkat, sehingga menghapus data aplikasi juga menghapus semua catatan.

## Akun Admin Bawaan

Saat pertama kali dijalankan, aplikasi membuat akun admin pada database lokal:

| Peran | Username | Password |
| --- | --- | --- |
| Admin | `admin` | `admin123` |

> Segera ubah/gunakan akun sendiri setelah masuk. Akun petugas hanya dapat dibuat oleh admin melalui menu **Akun Kontrol** setelah masuk sebagai admin.

## Pengujian

```bash
flutter analyze
flutter test
```

## Lisensi

Dirilis di bawah lisensi **MIT**. Silakan gunakan, pelajari, dan kembangkan kembali.

---

<div align="center">
  <sub>Dibuat dengan ❤️ oleh <a href="https://github.com/handikalis01-star">Handika Listiyanto</a></sub>
</div>
