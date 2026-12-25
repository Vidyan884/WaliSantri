import 'package:flutter/material.dart';

import '../app/app_theme.dart';

/// Bottom navigation melayang bergaya modern:
/// - container rounded dengan shadow lembut, lebar maksimal di tablet/desktop
/// - tombol "Bayar" berbentuk lingkaran di tengah yang menonjol ke atas
/// - menu lain bergaya outline dengan indikator titik aktif
/// - transisi warna/indikator sekitar 250ms
///
/// Urutan menu tidak berubah: Dashboard, Akademik, Bayar (tengah),
/// History, Pengaturan.
class ModernBottomBar extends StatefulWidget {
  const ModernBottomBar({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  final int selectedIndex;
  final ValueChanged<int> onTap;

  @override
  State<ModernBottomBar> createState() => _ModernBottomBarState();
}

class _ModernBottomBarState extends State<ModernBottomBar> {
  bool _bayarPressed = false;

  static const _items = <(IconData, IconData, String)>[
    (Icons.dashboard_outlined, Icons.dashboard, 'Dashboard'),
    (Icons.school_outlined, Icons.school, 'Akademik'),
    (
      Icons.account_balance_wallet_outlined,
      Icons.account_balance_wallet,
      'Bayar',
    ),
    (Icons.history_outlined, Icons.history, 'History'),
    (Icons.settings_outlined, Icons.settings, 'Pengaturan'),
  ];

  static const _bayarIndex = 2;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
      child: Align(
        // heightFactor 1: tinggi bar mengikuti isi (86), tidak meluas
        // mengisi slot bottomNavigationBar yang diberikan Scaffold.
        heightFactor: 1,
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SizedBox(
            height: 86,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Container navigasi
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 66,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.surface,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: scheme.outlineVariant),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: isDark ? 0.35 : 0.13,
                          ),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                  ),
                ),
                // Menu-menu normal (tengah dikosongkan untuk tombol Bayar)
                Positioned(
                  left: 8,
                  right: 8,
                  bottom: 0,
                  height: 66,
                  child: Row(
                    children: [
                      for (var i = 0; i < _items.length; i++)
                        Expanded(
                          child: i == _bayarIndex
                              ? const SizedBox.shrink()
                              : _NavItem(
                                  icon: _items[i].$1,
                                  selectedIcon: _items[i].$2,
                                  label: _items[i].$3,
                                  active: widget.selectedIndex == i,
                                  onTap: () => widget.onTap(i),
                                ),
                        ),
                    ],
                  ),
                ),
                // Tombol Bayar melayang di tengah
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Semantics(
                      button: true,
                      selected: widget.selectedIndex == _bayarIndex,
                      label: 'Bayar',
                      child: GestureDetector(
                        onTap: () => widget.onTap(_bayarIndex),
                        onTapDown: (_) => setState(() => _bayarPressed = true),
                        onTapUp: (_) => setState(() => _bayarPressed = false),
                        onTapCancel: () =>
                            setState(() => _bayarPressed = false),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedScale(
                              scale: _bayarPressed ? 0.92 : 1,
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeOut,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                width: 58,
                                height: 58,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: const LinearGradient(
                                    colors: [
                                      AppColors.primaryDark,
                                      AppColors.primary,
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  border: Border.all(
                                    color: scheme.surface,
                                    width: 3,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primary.withValues(
                                        alpha: _bayarPressed ? 0.25 : 0.38,
                                      ),
                                      blurRadius: _bayarPressed ? 8 : 16,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.account_balance_wallet_outlined,
                                  color: Colors.white,
                                  size: 27,
                                ),
                              ),
                            ),
                            const SizedBox(height: 3),
                            AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 250),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: widget.selectedIndex == _bayarIndex
                                    ? AppColors.primaryDark
                                    : (isDark
                                          ? Colors.white60
                                          : AppColors.textMuted),
                              ),
                              child: const Text('Bayar'),
                            ),
                          ],
                        ),
                      ),
                    ),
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

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = isDark ? AppColors.primary : AppColors.primaryDark;
    final inactiveColor = isDark ? Colors.white60 : AppColors.textMuted;
    final color = active ? activeColor : inactiveColor;

    return Semantics(
      button: true,
      selected: active,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        splashColor: AppColors.primary.withValues(alpha: 0.12),
        highlightColor: AppColors.primary.withValues(alpha: 0.06),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: ScaleTransition(scale: animation, child: child),
              ),
              child: Icon(
                active ? selectedIcon : icon,
                key: ValueKey<bool>(active),
                size: 24,
                color: color,
              ),
            ),
            const SizedBox(height: 3),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              style: TextStyle(
                fontSize: 11,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
              child: Text(label),
            ),
            const SizedBox(height: 3),
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              width: active ? 18 : 0,
              height: 3,
              decoration: BoxDecoration(
                color: activeColor,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
