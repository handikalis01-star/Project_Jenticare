import 'package:flutter/material.dart';

import 'chatbot_assistant.dart';
import 'ui_components.dart';

enum AppSection { dashboard, rekap, pengaturan }

/// Kerangka halaman responsif: sidebar pada layar lebar dan navigasi bawah
/// pada layar sempit. Hanya mengatur tampilan, bukan logika data.
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.section,
    required this.title,
    required this.body,
    this.subtitle,
    this.actions = const [],
    this.floatingActionButton,
  });

  final AppSection section;
  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final Widget body;
  final Widget? floatingActionButton;

  static const double _lebarSidebar = 264;
  static const double _breakpoint = 920;

  void _pindah(BuildContext context, AppSection tujuan) {
    if (tujuan == section) return;
    final rute = switch (tujuan) {
      AppSection.dashboard => '/dashboard',
      AppSection.rekap => '/rekap',
      AppSection.pengaturan => '/pengaturan',
    };
    Navigator.pushReplacementNamed(context, rute);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final lebar = constraints.maxWidth >= _breakpoint;
        if (lebar) {
          return Scaffold(
            floatingActionButton: _AksiMengambang(
              tambahan: floatingActionButton,
            ),
            body: Row(
              children: [
                SizedBox(
                  width: _lebarSidebar,
                  child: _Sidebar(
                    section: section,
                    onPilih: (tujuan) => _pindah(context, tujuan),
                  ),
                ),
                const VerticalDivider(width: 1),
                Expanded(
                  child: Column(
                    children: [
                      _Header(
                        title: title,
                        subtitle: subtitle,
                        actions: actions,
                      ),
                      Expanded(child: body),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(title: Text(title), actions: actions),
          drawer: Drawer(
            width: _lebarSidebar,
            child: _Sidebar(
              section: section,
              onPilih: (tujuan) {
                Navigator.pop(context);
                _pindah(context, tujuan);
              },
            ),
          ),
          body: body,
          bottomNavigationBar: NavigationBar(
            selectedIndex: section.index,
            onDestinationSelected: (index) =>
                _pindah(context, AppSection.values[index]),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.space_dashboard_outlined),
                selectedIcon: Icon(Icons.space_dashboard),
                label: 'Dashboard',
              ),
              NavigationDestination(
                icon: Icon(Icons.bar_chart_outlined),
                selectedIcon: Icon(Icons.bar_chart),
                label: 'Rekap',
              ),
              NavigationDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings),
                label: 'Pengaturan',
              ),
            ],
          ),
          floatingActionButton: _AksiMengambang(tambahan: floatingActionButton),
        );
      },
    );
  }
}

class _AksiMengambang extends StatelessWidget {
  const _AksiMengambang({this.tambahan});

  final Widget? tambahan;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const ChatbotLauncher(),
        if (tambahan != null) ...[const SizedBox(height: 12), tambahan!],
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.subtitle,
    required this.actions,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(28, 18, 24, 18),
      decoration: BoxDecoration(
        color: tema.colorScheme.surface.withValues(alpha: 0.85),
        border: Border(
          bottom: BorderSide(
            color: tema.dividerTheme.color ?? tema.dividerColor,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: tema.textTheme.titleLarge?.copyWith(fontSize: 22),
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          ...actions,
        ],
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.section, required this.onPilih});

  final AppSection section;
  final ValueChanged<AppSection> onPilih;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Container(
      color: tema.cardTheme.color,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      gradient: gradasiMerek().gradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.coronavirus_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'JentikCare',
                        style: tema.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'LOCAL',
                        style: tema.textTheme.labelSmall?.copyWith(
                          letterSpacing: 3,
                          color: tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            _NavItem(
              icon: Icons.space_dashboard_outlined,
              selectedIcon: Icons.space_dashboard,
              label: 'Dashboard',
              selected: section == AppSection.dashboard,
              onTap: () => onPilih(AppSection.dashboard),
            ),
            _NavItem(
              icon: Icons.bar_chart_outlined,
              selectedIcon: Icons.bar_chart,
              label: 'Rekap per RT',
              selected: section == AppSection.rekap,
              onTap: () => onPilih(AppSection.rekap),
            ),
            _NavItem(
              icon: Icons.settings_outlined,
              selectedIcon: Icons.settings,
              label: 'Pengaturan',
              selected: section == AppSection.pengaturan,
              onTap: () => onPilih(AppSection.pengaturan),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: tema.colorScheme.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: tema.colorScheme.primary.withValues(alpha: 0.2),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.health_and_safety_outlined,
                          size: 18,
                          color: tema.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'JentikCare Local',
                          style: tema.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Pendataan pemeriksaan jentik nyamuk secara lokal.',
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final warna = selected
        ? tema.colorScheme.primary
        : tema.colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: Material(
        color: selected
            ? tema.colorScheme.primary.withValues(alpha: 0.1)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(selected ? selectedIcon : icon, size: 20, color: warna),
                const SizedBox(width: 12),
                Text(
                  label,
                  style: tema.textTheme.labelLarge?.copyWith(
                    color: selected ? warna : tema.colorScheme.onSurface,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
