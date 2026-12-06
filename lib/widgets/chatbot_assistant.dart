import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'ui_components.dart';

/// Tombol asisten di kanan bawah yang membuka panel tanya-jawab edukasi
/// seputar jentik nyamuk.
class ChatbotLauncher extends StatelessWidget {
  const ChatbotLauncher({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      heroTag: 'chatbot-jentik',
      tooltip: 'Tanya Asisten Jentik',
      onPressed: () => bukaChat(context),
      child: const Icon(Icons.smart_toy_outlined),
    );
  }
}

void bukaChat(BuildContext context) {
  showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Tutup asisten',
    barrierColor: Colors.black.withValues(alpha: 0.35),
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (context, _, _) {
      return Align(
        alignment: Alignment.bottomRight,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: _ChatPanel(),
          ),
        ),
      );
    },
    transitionBuilder: (context, animation, _, child) {
      final curve = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curve,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.92, end: 1).animate(curve),
          alignment: Alignment.bottomRight,
          child: child,
        ),
      );
    },
  );
}

class _Pesan {
  const _Pesan(this.teks, {required this.dariBot});

  final String teks;
  final bool dariBot;
}

class _ChatPanel extends StatefulWidget {
  @override
  State<_ChatPanel> createState() => _ChatPanelState();
}

class _ChatPanelState extends State<_ChatPanel> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  final List<_Pesan> _pesan = [
    const _Pesan(
      'Halo! Saya Asisten JentikCare. Tanyakan apa saja tentang cara '
      'membersihkan tempat penampungan air dan mencegah jentik nyamuk '
      'berkembang biak.',
      dariBot: true,
    ),
  ];
  bool _mengetik = false;

  static const List<String> _saran = [
    'Cara membersihkan bak mandi',
    'Cara mencegah jentik',
    'Apa itu 3M Plus?',
    'Apakah fogging cukup?',
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _gulir() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent + 80,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  void _kirim([String? teks]) {
    final isi = (teks ?? _ctrl.text).trim();
    if (isi.isEmpty || _mengetik) return;
    setState(() {
      _pesan.add(_Pesan(isi, dariBot: false));
      _ctrl.clear();
      _mengetik = true;
    });
    _gulir();

    final jeda = Duration(milliseconds: 450 + math.min(isi.length * 10, 700));
    Future.delayed(jeda, () {
      if (!mounted) return;
      setState(() {
        _pesan.add(_Pesan(AsistenJentik.jawab(isi), dariBot: true));
        _mengetik = false;
      });
      _gulir();
    });
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final ukuran = MediaQuery.sizeOf(context);
    final lebar = math.min(ukuran.width - 32, 390.0);
    final tinggi = math.min(ukuran.height - 48, 600.0);

    return Material(
      color: Colors.transparent,
      child: Container(
        width: lebar,
        height: tinggi,
        decoration: BoxDecoration(
          color: tema.cardTheme.color ?? tema.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.18),
              blurRadius: 30,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            _header(tema),
            Expanded(child: _daftarPesan(tema)),
            _saranCepat(),
            _input(tema),
          ],
        ),
      ),
    );
  }

  Widget _header(ThemeData tema) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      decoration: gradasiMerek(),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: Colors.white.withValues(alpha: 0.18),
            child: const Icon(
              Icons.smart_toy_outlined,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Asisten JentikCare',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: Color(0xFF86EFAC),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Siap membantu',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Tutup',
            onPressed: () => Navigator.of(context).pop(),
            icon: Icon(
              Icons.close,
              color: Colors.white.withValues(alpha: 0.9),
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _daftarPesan(ThemeData tema) {
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 8),
      itemCount: _pesan.length + (_mengetik ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= _pesan.length) {
          return const _IndikatorMengetik();
        }
        return _GelembungPesan(pesan: _pesan[index]);
      },
    );
  }

  Widget _saranCepat() {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: _saran.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          return ActionChip(
            label: Text(_saran[i], style: const TextStyle(fontSize: 11)),
            visualDensity: VisualDensity.compact,
            onPressed: () => _kirim(_saran[i]),
          );
        },
      ),
    );
  }

  Widget _input(ThemeData tema) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _ctrl,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _kirim(),
              decoration: const InputDecoration(
                hintText: 'Tulis pertanyaan...',
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            tooltip: 'Kirim',
            onPressed: _kirim,
            icon: const Icon(Icons.send_rounded, size: 20),
          ),
        ],
      ),
    );
  }
}

class _GelembungPesan extends StatelessWidget {
  const _GelembungPesan({required this.pesan});

  final _Pesan pesan;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final bot = pesan.dariBot;
    final bubble = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bot
            ? tema.colorScheme.surfaceContainerHighest.withValues(alpha: 0.7)
            : tema.colorScheme.primary,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(14),
          topRight: const Radius.circular(14),
          bottomLeft: Radius.circular(bot ? 4 : 14),
          bottomRight: Radius.circular(bot ? 14 : 4),
        ),
      ),
      child: Text(
        pesan.teks,
        style: tema.textTheme.bodySmall?.copyWith(
          height: 1.45,
          color: bot ? tema.colorScheme.onSurface : tema.colorScheme.onPrimary,
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: bot
            ? MainAxisAlignment.start
            : MainAxisAlignment.end,
        children: [
          if (bot) ...[
            CircleAvatar(
              radius: 14,
              backgroundColor: tema.colorScheme.primaryContainer,
              child: Icon(
                Icons.smart_toy_outlined,
                size: 16,
                color: tema.colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(child: bubble),
        ],
      ),
    );
  }
}

class _IndikatorMengetik extends StatelessWidget {
  const _IndikatorMengetik();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: tema.colorScheme.primaryContainer,
            child: Icon(
              Icons.smart_toy_outlined,
              size: 16,
              color: tema.colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: tema.colorScheme.surfaceContainerHighest.withValues(
                alpha: 0.7,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: tema.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Asisten sedang mengetik...',
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Pengetahuan {
  const _Pengetahuan(this.kataKunci, this.jawaban);

  final List<String> kataKunci;
  final String jawaban;
}

/// Basis pengetahuan lokal seputar pemberantasan sarang nyamuk.
class AsistenJentik {
  AsistenJentik._();

  static const List<_Pengetahuan> _basis = [
    _Pengetahuan(
      [
        'halo',
        'hai',
        'hi',
        'assalam',
        'selamat pagi',
        'selamat siang',
        'selamat malam',
      ],
      'Halo! Ada yang bisa saya bantu? Anda bisa bertanya tentang cara '
      'menguras bak mandi, menutup penampungan air, memanfaatkan barang '
      'bekas, atau mencegah jentik berkembang biak.',
    ),
    _Pengetahuan(
      [
        '3m',
        'menguras',
        'menutup',
        'mendaur ulang',
        'pemberantasan sarang',
        'psn',
      ],
      '3M Plus adalah langkah utama mencegah demam berdarah:\n'
      '1. Menguras tempat penampungan air minimal seminggu sekali dan '
      'menyikat dindingnya.\n'
      '2. Menutup rapat penampungan air agar nyamuk tidak bisa bertelur.\n'
      '3. Mendaur ulang atau memanfaatkan barang bekas yang bisa menampung '
      'air.\n'
      'Plus: pakai kelambu, obat nyamuk, ikan pemakan jentik, dan jaga '
      'kebersihan lingkungan.',
    ),
    _Pengetahuan(
      ['bak mandi', 'kamar mandi', 'tandon', 'bak', 'ember', 'drum'],
      'Cara membersihkan bak mandi:\n'
      '1. Kuras seluruh air, lalu sikat dinding dan dasar bak.\n'
      '2. Bilas dan keringkan sebelum diisi kembali.\n'
      '3. Lakukan minimal seminggu sekali.\n'
      '4. Tutup bak atau tandon agar nyamuk tidak masuk.\n'
      '5. Periksa juga celah, keran, dan talang yang berpotensi menampung '
      'air.',
    ),
    _Pengetahuan(
      [
        'mencegah',
        'cegah',
        'pencegahan',
        'berkembang biak',
        'berkembangbiak',
        'bertelur',
      ],
      'Untuk mencegah jentik berkembang biak: hilangkan semua genangan air, '
      'kuras dan tutup penampungan air seminggu sekali, bersihkan talang '
      'dan pot bunga, simpan barang bekas di tempat kering, dan jaga '
      'saluran air tetap lancar. Lakukan gerakan 3M Plus secara rutin, '
      'tidak hanya saat musim hujan.',
    ),
    _Pengetahuan(
      [
        'tempat bunga',
        'vas',
        'dispenser',
        'pot',
        'talang',
        'ban bekas',
        'wadah',
        'penampungan',
        'tempat air',
      ],
      'Wadah yang sering menjadi tempat jentik: bak mandi, tandon, ember, '
      'drum, tempat bunga/vas, penampung dispenser, talang air, ban bekas, '
      'dan botol terbuka. Kosongkan atau tutup wadah tersebut, ganti air '
      'vas bunga minimal seminggu sekali, dan balikkan barang bekas agar '
      'air tidak tergenang.',
    ),
    _Pengetahuan(
      ['abate', 'temephos', 'larvasida', 'obat jentik', 'bubuk'],
      'Abate (temephos) adalah larvasida untuk membunuh jentik di '
      'penampungan air. Dosisnya biasanya 1 gram per 10 liter air. '
      'Gunakan sesuai petunjuk pada kemasan dan jangan berlebihan. Untuk '
      'penampungan air minum, ikuti anjuran petugas kesehatan setempat.',
    ),
    _Pengetahuan(
      ['ikan', 'cupang', 'guppy', 'pemakan jentik'],
      'Ikan pemakan jentik seperti cupang, guppy, dan ikan mas kecil bisa '
      'dipelihara di penampungan air yang lebar. Ikan membantu memakan '
      'jentik sehingga populasi nyamuk berkurang. Tetap kuras dan bersihkan '
      'wadah secara berkala agar tidak menjadi sarang baru.',
    ),
    _Pengetahuan(
      ['fogging', 'pengasapan', 'asap', 'nyamuk dewasa'],
      'Fogging hanya membunuh nyamuk dewasa dan sifatnya sementara. Fogging '
      'tidak membunuh jentik, sehingga jika genangan air dibiarkan, nyamuk '
      'akan kembali muncul. Fogging perlu disertai pemberantasan sarang '
      'nyamuk (3M Plus) secara rutin. Fogging dilakukan petugas saat ada '
      'kasus atau risiko tinggi, bukan sebagai satu-satunya solusi.',
    ),
    _Pengetahuan(
      ['gejala', 'dbd', 'demam berdarah', 'demam', 'trombosit', 'sakit'],
      'Gejala demam berdarah yang perlu diwaspadai: demam tinggi mendadak, '
      'nyeri kepala, nyeri otot dan sendi, mual, serta bintik merah pada '
      'kulit. Jika muncul gejala tersebut, segera periksa ke fasilitas '
      'kesehatan terdekat dan jangan menunda. Informasi ini bersifat '
      'edukatif, bukan pengganti pemeriksaan dokter.',
    ),
    _Pengetahuan(
      ['tanaman', 'serai', 'lavender', 'kemangi', 'pengusir nyamuk', 'wangi'],
      'Beberapa tanaman seperti serai, lavender, kemangi, dan daun mint '
      'memiliki aroma yang tidak disukai nyamuk. Tanaman ini bisa menjadi '
      'pelengkap, tetapi tidak cukup menggantikan 3M Plus. Tetap hilangkan '
      'genangan air sebagai langkah utama.',
    ),
    _Pengetahuan(
      ['pakaian', 'gantungan', 'lemari', 'kain'],
      'Jangan menggantung pakaian terlalu lama di dalam ruangan karena nyamuk '
      'senang beristirahat di kain. Simpan pakaian di lemari, dan bila '
      'menggantung, pastikan ruangan berventilasi serta tidak lembap.',
    ),
    _Pengetahuan(
      ['got', 'selokan', 'saluran', 'air menggenang', 'genangan', 'hujan'],
      'Genangan air di got, selokan, atau jalan menjadi tempat favorit nyamuk '
      'bertelur. Bersihkan saluran dari sampah, perbaiki drainase yang '
      'tersumbat, dan timbun atau alirkan genangan. Setelah hujan, periksa '
      'kembali wadah di sekitar rumah.',
    ),
    _Pengetahuan(
      ['kelambu', 'losion', 'lotion', 'repellent', 'anti nyamuk', 'gigitan'],
      'Lindungi diri dengan kelambu saat tidur, pakaian lengan panjang, dan '
      'losion anti nyamuk. Ini melengkapi 3M Plus, bukan menggantikannya. '
      'Untuk anak-anak, gunakan produk sesuai usia dan anjuran pada '
      'kemasan.',
    ),
    _Pengetahuan(
      ['kader', 'pemeriksaan', 'abj', 'angka bebas jentik', 'laporan'],
      'Angka Bebas Jentik (ABJ) adalah persentase rumah yang diperiksa dan '
      'tidak ditemukan jentik. Target nasional ABJ minimal 80%. Kader '
      'melakukan pemeriksaan rutin, mencatat hasilnya, lalu mengedukasi '
      'warga untuk melakukan 3M Plus.',
    ),
    _Pengetahuan(
      ['terima kasih', 'makasih', 'thanks', 'thank you'],
      'Sama-sama! Jaga selalu kebersihan penampungan air dan lakukan 3M Plus '
      'secara rutin. Jika ada pertanyaan lain, silakan tanya lagi.',
    ),
  ];

  static String jawab(String pertanyaan) {
    final t = pertanyaan.toLowerCase();
    int skorTerbaik = 0;
    String? jawabanTerbaik;

    for (final pengetahuan in _basis) {
      int skor = 0;
      for (final kata in pengetahuan.kataKunci) {
        if (t.contains(kata)) skor += kata.length;
      }
      if (skor > skorTerbaik) {
        skorTerbaik = skor;
        jawabanTerbaik = pengetahuan.jawaban;
      }
    }

    if (jawabanTerbaik != null) return jawabanTerbaik;
    return 'Maaf, saya belum menemukan jawaban untuk pertanyaan itu. Coba '
        'tanyakan tentang cara menguras bak mandi, 3M Plus, abate, ikan '
        'pemakan jentik, atau cara mencegah jentik berkembang biak.';
  }
}
