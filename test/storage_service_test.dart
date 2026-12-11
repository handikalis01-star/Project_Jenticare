import 'package:flutter_test/flutter_test.dart';
import 'package:jentikcare_local/models/pemeriksaan.dart';
import 'package:jentikcare_local/models/pengaturan.dart';
import 'package:jentikcare_local/models/warga.dart';
import 'package:jentikcare_local/services/local_storage_service.dart';

void main() {
  setUp(() async {
    await LocalStorageService.initForTest();
  });

  test('menyimpan dan membaca pemeriksaan', () async {
    final pemeriksaan = Pemeriksaan(
      id: '1',
      tanggal: DateTime(2026, 1, 2),
      nik: '3201010101010001',
      namaKepalaKeluarga: 'Budi',
      alamat: 'Jalan Melati 1',
      rt: '03',
      jumlahPenampunganDiperiksa: 10,
      jumlahPositifJentik: 2,
      jenisPenampunganPositif: 'Bak',
      tindakan: 'Buang',
      catatan: 'Periksa ulang',
    );

    await LocalStorageService.tambahPemeriksaan(pemeriksaan);
    final data = await LocalStorageService.bacaSemuaPemeriksaan();

    expect(data, hasLength(1));
    expect(data.first.nik, '3201010101010001');
    expect(data.first.namaKepalaKeluarga, 'Budi');
    expect(data.first.jumlahPositifJentik, 2);
  });

  test('mengubah dan menghapus pemeriksaan', () async {
    final awal = Pemeriksaan(
      id: '2',
      tanggal: DateTime(2026, 2, 3),
      namaKepalaKeluarga: 'Siti',
      alamat: 'Jalan Mawar 2',
      rt: '04',
      jumlahPenampunganDiperiksa: 5,
      jumlahPositifJentik: 0,
      jenisPenampunganPositif: 'Drum',
      tindakan: 'Tutup',
      catatan: '',
    );
    await LocalStorageService.tambahPemeriksaan(awal);

    final diubah = Pemeriksaan(
      id: awal.id,
      tanggal: awal.tanggal,
      namaKepalaKeluarga: 'Siti Aminah',
      alamat: awal.alamat,
      rt: awal.rt,
      jumlahPenampunganDiperiksa: awal.jumlahPenampunganDiperiksa,
      jumlahPositifJentik: 1,
      jenisPenampunganPositif: awal.jenisPenampunganPositif,
      tindakan: awal.tindakan,
      catatan: awal.catatan,
    );
    await LocalStorageService.ubahPemeriksaan(diubah);

    var data = await LocalStorageService.bacaSemuaPemeriksaan();
    expect(data.first.namaKepalaKeluarga, 'Siti Aminah');

    await LocalStorageService.hapusPemeriksaan(awal.id);
    data = await LocalStorageService.bacaSemuaPemeriksaan();
    expect(data, isEmpty);
  });

  test('menambah, mengubah sandi, dan menghapus akun petugas', () async {
    final ditambah = await LocalStorageService.daftarPengguna(
      nama: 'petugas1',
      email: 'petugas1@example.com',
      sandi: 'rahasia',
      peran: 'petugas',
    );
    expect(ditambah, isTrue);

    var petugas = await LocalStorageService.bacaSemuaPengguna(peran: 'petugas');
    expect(petugas, hasLength(1));
    expect(petugas.first.nama, 'petugas1');

    final diubah = await LocalStorageService.ubahSandiPengguna(
      nama: 'petugas1',
      sandi: 'sandibaru',
    );
    expect(diubah, isTrue);
    expect(
      await LocalStorageService.loginPengguna(
        nama: 'petugas1',
        sandi: 'sandibaru',
      ),
      isNotNull,
    );

    expect(await LocalStorageService.hapusPengguna('petugas1'), isTrue);
    petugas = await LocalStorageService.bacaSemuaPengguna(peran: 'petugas');
    expect(petugas, isEmpty);
  });

  test('menyimpan, mengubah, dan menghapus data warga', () async {
    final warga = Warga(
      id: 'w1',
      nik: '3201010101010001',
      nama: 'Budi',
      alamat: 'Jalan Melati 1',
      rt: '03',
      noTelepon: '08123456789',
      fotoProfil: 'data:image/png;base64,AA==',
      fotoKtp: 'data:image/png;base64,AA==',
    );
    await LocalStorageService.tambahWarga(warga);

    var data = await LocalStorageService.bacaSemuaWarga();
    expect(data, hasLength(1));
    expect(data.first.nik, '3201010101010001');
    expect(data.first.adaFotoKtp, isTrue);

    await LocalStorageService.ubahWarga(
      Warga(
        id: warga.id,
        nik: warga.nik,
        nama: 'Budi Santoso',
        alamat: warga.alamat,
        rt: warga.rt,
      ),
    );
    data = await LocalStorageService.bacaSemuaWarga();
    expect(data.first.nama, 'Budi Santoso');
    expect(data.first.adaFotoKtp, isFalse);

    await LocalStorageService.hapusWarga(warga.id);
    data = await LocalStorageService.bacaSemuaWarga();
    expect(data, isEmpty);
  });

  test('menyimpan dan membaca pengaturan', () async {
    await LocalStorageService.simpanPengaturan(
      const Pengaturan(
        namaPetugas: 'Petugas A',
        wilayahTugas: 'RW 05',
        temaGelap: true,
      ),
    );
    await LocalStorageService.simpanTemaGelap(false);

    final pengaturan = await LocalStorageService.bacaPengaturan();
    expect(pengaturan.namaPetugas, 'Petugas A');
    expect(pengaturan.wilayahTugas, 'RW 05');
    expect(pengaturan.temaGelap, isFalse);
  });
}
