import 'package:flutter/material.dart';

import '../models/pemeriksaan.dart';
import '../services/storage_service.dart';
import '../widgets/app_shell.dart';
import '../widgets/ui_components.dart';

class RekapPage extends StatefulWidget {
  const RekapPage({super.key});

  @override
  State<RekapPage> createState() => _RekapPageState();
}

class _RekapPageState extends State<RekapPage> {
  List<Pemeriksaan> _data = [];
  bool _memuat = true;
  String? _pesanError;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      final data = await StorageService.bacaSemuaPemeriksaan();
      if (!mounted) return;
      setState(() {
        _data = data;
        _pesanError = null;
        _memuat = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _data = [];
        _pesanError = e.toString();
        _memuat = false;
      });
    }
  }

  List<RekapRT> get _rekap {
    final Map<String, RekapRT> tmp = {};
    for (final r in _data) {
      tmp.update(
        r.rt,
        (existing) => RekapRT(
          rt: r.rt,
          totalDiperiksa: existing.totalDiperiksa + 1,
          totalPositif: existing.totalPositif + (r.positif ? 1 : 0),
        ),
        ifAbsent: () => RekapRT(
          rt: r.rt,
          totalDiperiksa: 1,
          totalPositif: r.positif ? 1 : 0,
        ),
      );
    }
    final list = tmp.values.toList()..sort((a, b) => a.rt.compareTo(b.rt));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final rekap = _rekap;
    final totalDiperiksa = _data.length;
    final totalPositif = _data.where((r) => r.positif).length;
    final abj = totalDiperiksa == 0
        ? 0.0
        : ((totalDiperiksa - totalPositif) / totalDiperiksa) * 100;

    return AppShell(
      section: AppSection.rekap,
      title: 'Rekap per RT',
      subtitle: 'Akumulasi hasil pemeriksaan berdasarkan wilayah RT',
      body: _memuat
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_pesanError != null) ...[
                        _bannerError(),
                        const SizedBox(height: 16),
                      ],
                      _ringkasan(totalDiperiksa, totalPositif, abj),
                      const SizedBox(height: 20),
                      SectionHeader(
                        title: 'Rekap per Wilayah',
                        subtitle:
                            '${rekap.length} RT memiliki data pemeriksaan',
                      ),
                      const SizedBox(height: 12),
                      if (rekap.isEmpty)
                        AppCard(
                          child: const EmptyState(
                            icon: Icons.bar_chart_outlined,
                            title: 'Belum ada data rekap',
                            message:
                                'Rekap akan muncul otomatis setelah data '
                                'pemeriksaan ditambahkan di dashboard.',
                          ),
                        )
                      else
                        _tabelRekap(rekap),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _bannerError() {
    final tema = Theme.of(context);
    final warna = tema.colorScheme.error;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: warna.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Icon(Icons.cloud_off_outlined, size: 20, color: warna),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Gagal memuat rekap dari penyimpanan lokal: $_pesanError',
              style: tema.textTheme.bodySmall?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _memuat = true;
                _pesanError = null;
              });
              _muat();
            },
            child: const Text('Coba lagi'),
          ),
        ],
      ),
    );
  }

  Widget _ringkasan(int totalDiperiksa, int totalPositif, double abj) {
    return LayoutBuilder(
      builder: (context, c) {
        final kolom = c.maxWidth >= 720 ? 3 : 1;
        final lebar = (c.maxWidth - (kolom - 1) * 16) / kolom;
        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            SizedBox(
              width: lebar,
              child: StatCard(
                label: 'Total Rumah Diperiksa',
                value: totalDiperiksa.toString(),
                icon: Icons.home_outlined,
                color: const Color(0xFF15803D),
              ),
            ),
            SizedBox(
              width: lebar,
              child: StatCard(
                label: 'Total Positif Jentik',
                value: totalPositif.toString(),
                icon: Icons.warning_amber_rounded,
                color: const Color(0xFFDC2626),
              ),
            ),
            SizedBox(
              width: lebar,
              child: StatCard(
                label: 'Angka Bebas Jentik',
                value: '${abj.toStringAsFixed(1)}%',
                icon: Icons.insights_outlined,
                color: const Color(0xFF2563EB),
                caption: 'Dari seluruh rumah',
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _tabelRekap(List<RekapRT> rekap) {
    return LayoutBuilder(
      builder: (context, c) {
        final lebar = c.maxWidth >= 680;
        return AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              if (lebar) _headerTabel(),
              for (int i = 0; i < rekap.length; i++) ...[
                if (i > 0) const Divider(),
                if (lebar) _barisTabel(rekap[i]) else _kartuItem(rekap[i]),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _headerTabel() {
    final tema = Theme.of(context);
    final gaya = tema.textTheme.labelSmall?.copyWith(
      fontWeight: FontWeight.w700,
      letterSpacing: 0.4,
      color: tema.colorScheme.onSurfaceVariant,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      color: tema.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
      child: Row(
        children: [
          Expanded(flex: 2, child: Text('RT', style: gaya)),
          Expanded(flex: 2, child: Text('RUMAH DIPERIKSA', style: gaya)),
          Expanded(flex: 2, child: Text('POSITIF', style: gaya)),
          Expanded(flex: 4, child: Text('ANGKA BEBAS JENTIK', style: gaya)),
        ],
      ),
    );
  }

  Widget _barisTabel(RekapRT r) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: tema.colorScheme.primaryContainer,
                  child: Text(
                    r.rt,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: tema.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text('RT ${r.rt}', style: tema.textTheme.titleSmall),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${r.totalDiperiksa} rumah',
              style: tema.textTheme.bodyMedium,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${r.totalPositif}',
              style: tema.textTheme.bodyMedium?.copyWith(
                color: r.totalPositif > 0
                    ? const Color(0xFFDC2626)
                    : tema.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(flex: 4, child: _progressABJ(r.abj)),
        ],
      ),
    );
  }

  Widget _kartuItem(RekapRT r) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('RT ${r.rt}', style: Theme.of(context).textTheme.titleSmall),
              const Spacer(),
              Text(
                '${r.totalDiperiksa} rumah · ${r.totalPositif} positif',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _progressABJ(r.abj),
        ],
      ),
    );
  }

  Widget _progressABJ(double nilai) {
    final tema = Theme.of(context);
    final warna = nilai >= 80
        ? const Color(0xFF15803D)
        : (nilai >= 60 ? const Color(0xFFD97706) : const Color(0xFFDC2626));
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: (nilai / 100).clamp(0, 1),
              minHeight: 8,
              color: warna,
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 52,
          child: Text(
            '${nilai.toStringAsFixed(1)}%',
            textAlign: TextAlign.right,
            style: tema.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: warna,
            ),
          ),
        ),
      ],
    );
  }
}

class RekapRT {
  final String rt;
  final int totalDiperiksa;
  final int totalPositif;
  RekapRT({
    required this.rt,
    required this.totalDiperiksa,
    required this.totalPositif,
  });
  double get abj {
    if (totalDiperiksa == 0) return 0;
    return ((totalDiperiksa - totalPositif) / totalDiperiksa) * 100;
  }
}
