<div align="center">

<img src="docs/banner.svg" alt="JentikCare" width="100%"/>

# JentikCare

**Sistem pencatatan pemeriksaan jentik nyamuk untuk kader kesehatan.**
Catat, pantau, dan rekap hasil pemeriksaan jentik dalam satu aplikasi yang ringan.

<br/>

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=flat-square&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.13-0175C2?style=flat-square&logo=dart&logoColor=white)
![Node.js](https://img.shields.io/badge/Node.js-%E2%89%A522.5-339933?style=flat-square&logo=nodedotjs&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-Database-003B57?style=flat-square&logo=sqlite&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-16A34A?style=flat-square&logo=opensourceinitiative&logoColor=white)

</div>

---

## Tentang

**JentikCare** adalah aplikasi pencatatan Pemberantasan Sarang Nyamuk (PSN) yang membantu kader memeriksa penampungan air, mencatat temuan jentik, menyimpan foto wadah, hingga memantau Angka Bebas Jentik (ABJ) per wilayah.

Aplikasi dibangun dengan **Flutter** (Android, iOS, Web, Desktop) dan backend **Node.js + SQLite** yang ringan serta mudah dijalankan secara lokal maupun di server sendiri.

## Fitur Utama

| Fitur | Deskripsi |
| --- | --- |
| Pencatatan pemeriksaan | Input data kepala keluarga, alamat, RT, jumlah penampungan, dan temuan jentik |
| Foto wadah | Lampirkan foto penampungan air langsung dari kamera atau galeri |
| Lokasi GPS | Simpan koordinat lokasi pemeriksaan dan tampilkan di peta |
| Dashboard & rekap | Statistik total pemeriksaan, kasus positif, dan nilai ABJ |
| Pencarian & filter | Cari berdasarkan nama kepala keluarga, status, atau RT |
| Multi-peran | Admin (CRUD penuh) dan Petugas (tambah & lihat data) |
| Pengaturan | Profil petugas, wilayah tugas, nomor telepon, dan tema gelap |
| Asisten chatbot | Bantuan informasi seputar PSN di dalam aplikasi |

## Teknologi

<div align="center">

| Lapisan | Teknologi |
| --- | --- |
| Frontend | Flutter, Material 3, `flutter_map`, `geolocator`, `image_picker` |
| Backend | Node.js (`node:http`), REST API |
| Database | SQLite (`node:sqlite`) |
| Autentikasi | Token sesi Bearer + `scrypt` password hashing |

</div>

## Struktur Proyek

```text
Project_Jenticare/
├── lib/                  # Kode aplikasi Flutter
│   ├── models/           # Model data (Pemeriksaan, Pengaturan)
│   ├── pages/            # Halaman login, dashboard, form, rekap, detail
│   ├── services/         # API client, auth, storage, lokasi, foto
│   ├── theme/            # Tema terang & gelap
│   ├── widgets/          # Komponen UI, chatbot, app shell
│   └── main.dart         # Entry point aplikasi
├── server/               # Backend Node.js + SQLite
│   ├── server.js         # HTTP server & REST API
│   ├── db.js             # Skema & query database
│   └── data/             # Database lokal (tidak di-commit)
├── test/                 # Unit & widget test
├── web/                  # Aset platform web
├── android/ ios/ macos/ linux/ windows/
├── docs/                 # Banner & logo untuk dokumentasi
└── pubspec.yaml
```

## Menjalankan Aplikasi

### Prasyarat

- [Flutter](https://docs.flutter.dev/get-started/install) (Dart `>= 3.13.5`)
- [Node.js](https://nodejs.org/) `>= 22.5.0` (wajib untuk `node:sqlite`)

### 1. Jalankan backend

```bash
cd server
npm start
```

Server berjalan di `http://localhost:3000`. Database akan dibuat otomatis di `server/data/jentikcare.db`.

### 2. Jalankan aplikasi Flutter

```bash
flutter pub get
flutter run -d chrome      # atau: flutter run -d windows / android
```

Aplikasi otomatis mengarah ke `http://localhost:3000`. Untuk server lain:

```bash
flutter run --dart-define=API_BASE_URL=https://domain-anda.com
```

### Build web

```bash
flutter build web --dart-define=API_BASE_URL=https://domain-anda.com
```

Hasil build di `build/web` akan otomatis disajikan oleh backend saat `npm start`.

## Akun Admin Bawaan

Saat pertama kali dijalankan, backend membuat akun admin:

| Peran | Username | Password |
| --- | --- | --- |
| Admin | `admin` | `admin123` |

> Ganti password bawaan dengan mengatur variabel lingkungan `ADMIN_PASSWORD` sebelum menjalankan server pertama kali.

## REST API

| Method | Endpoint | Akses | Fungsi |
| --- | --- | --- | --- |
| `GET` | `/api/health` | Publik | Cek status server |
| `POST` | `/api/register` | Publik | Registrasi akun baru |
| `POST` | `/api/login` | Publik | Login & ambil token |
| `POST` | `/api/logout` | Login | Akhiri sesi |
| `GET` | `/api/pengguna` | Admin | Daftar pengguna |
| `GET` | `/api/pengaturan` | Publik | Baca pengaturan |
| `PUT` | `/api/pengaturan` | Login | Simpan pengaturan |
| `GET` | `/api/pemeriksaan` | Login | Daftar pemeriksaan |
| `GET` | `/api/pemeriksaan/:id` | Login | Detail pemeriksaan |
| `POST` | `/api/pemeriksaan` | Login | Tambah pemeriksaan |
| `PUT` | `/api/pemeriksaan/:id` | Admin | Ubah pemeriksaan |
| `DELETE` | `/api/pemeriksaan/:id` | Admin | Hapus pemeriksaan |

## Pengujian

```bash
flutter test
```

## Lisensi

Dirilis di bawah lisensi **MIT**. Silakan gunakan, pelajari, dan kembangkan kembali.

---

<div align="center">
  <sub>Dibuat dengan ❤️ oleh <a href="https://github.com/handikalis01-star">Handika Listiyanto</a></sub>
</div>
