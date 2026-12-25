import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/app_theme.dart';

/// Bottom navigation melayang dengan gaya "bubble aktif" (sesuai contoh):
/// - menu yang aktif naik ke atas dalam lingkaran putih yang menonjol
///   keluar dari bar
/// - lingkaran aktif BERPINDAH ke menu yang dipilih mengikuti jalur
///   melengkung (arc hop: naik di tengah perjalanan, turun di tujuan,
///   sinus terhadap progres animasi) sambil memantul kecil
/// - ikon aktif tampil filled di dalam lingkaran; label aktif tebal
/// - ikon & label non-aktif tampil outline/abu di dalam bar
///
/// Urutan menu tidak berubah: Dashboard, Akademik, Bayar, History, Pengaturan.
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

class _ModernBottomBarState extends State<ModernBottomBar>
    with TickerProviderStateMixin {
  late final AnimationController _bounce;
  late final Animation<double> _bubbleScale;
  late final AnimationController _slide;

  /// Indeks pecahan tempat lingkaran mulai bergerak & tujuan akhirnya,
  /// agar perpindahan cepat beruntun tetap mulus dari posisi terakhir.
  double _fromIndex = 0;
  int _toIndex = 0;

  double get _currentIndex {
    final t = Curves.easeInOutCubic.transform(_slide.value);
    return _fromIndex + (_toIndex - _fromIndex) * t;
  }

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

  static const double _barHeight = 78;
  static const double _bubbleSize = 62;
  static const double _totalHeight = 108;

  @override
  void initState() {
    super.initState();
    _bounce = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    );
    _bubbleScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1, end: 1.14), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.14, end: 1), weight: 60),
    ]).animate(CurvedAnimation(parent: _bounce, curve: Curves.easeOut));
    _slide = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _toIndex = widget.selectedIndex;
    _fromIndex = _toIndex.toDouble();
    _slide.value = 1; // Diam di tujuan awal, tidak meluncur saat dibuka.
    _bounce.forward();
  }

  @override
  void didUpdateWidget(ModernBottomBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedIndex != oldWidget.selectedIndex) {
      _fromIndex = _currentIndex;
      _toIndex = widget.selectedIndex;
      _slide.forward(from: 0);
      _bounce.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _bounce.dispose();
    _slide.dispose();
    super.dispose();
  }

  void _tap(int index) {
    HapticFeedback.selectionClick();
    widget.onTap(index);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(left: 16, right: 16, bottom: 10),
      child: Align(
        heightFactor: 1,
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 550),
            curve: Curves.easeOut,
            builder: (context, t, child) => Opacity(
              opacity: t.clamp(0, 1),
              child: Transform.translate(
                offset: Offset(0, (1 - t) * 20),
                child: child,
              ),
            ),
            child: SizedBox(
              height: _totalHeight,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final barWidth = constraints.maxWidth;
                  final itemWidth = barWidth / _items.length;

                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // Bar putih melayang
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: _barHeight,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: scheme.surface,
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(color: scheme.outlineVariant),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primaryDeep.withValues(
                                  alpha: isDark ? 0.45 : 0.12,
                                ),
                                blurRadius: 28,
                                spreadRadius: -6,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Ikon + label tiap menu di dalam bar
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: _barHeight,
                        child: Row(
                          children: [
                            for (var i = 0; i < _items.length; i++)
                              Expanded(
                                child: _BarItem(
                                  icon: _items[i].$1,
                                  selectedIcon: _items[i].$2,
                                  label: _items[i].$3,
                                  active: widget.selectedIndex == i,
                                  onTap: () => _tap(i),
                                ),
                              ),
                          ],
                        ),
                      ),
                      // Lingkaran aktif yang berpindah ke menu terpilih
                      // mengikuti jalur melengkung: posisinya dihitung dari
                      // animasi _slide — naik mengikuti busur sinus di tengah
                      // perjalanan (hop), turun kembali di tujuan.
                      AnimatedBuilder(
                        animation: Listenable.merge([_slide, _bounce]),
                        builder: (context, child) {
                          final rawT = _slide.value;
                          final t = Curves.easeInOutCubic.transform(rawT);
                          final fromCenter =
                              itemWidth * _fromIndex + itemWidth / 2;
                          final toCenter = itemWidth * _toIndex + itemWidth / 2;
                          final centerX =
                              fromCenter + (toCenter - fromCenter) * t;
                          final hop = math.sin(rawT * math.pi) * 26;
                          return Positioned(
                            left: centerX - _bubbleSize / 2,
                            top: -hop,
                            child: Transform.scale(
                              scale: _bubbleScale.value,
                              child: child,
                            ),
                          );
                        },
                        child: IgnorePointer(
                          child: SizedBox(
                            width: _bubbleSize,
                            height: _bubbleSize,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  width: _bubbleSize,
                                  height: _bubbleSize,
                                  decoration: BoxDecoration(
                                    color: scheme.surface,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: isDark ? 0.35 : 0.12,
                                        ),
                                        blurRadius: 14,
                                        offset: const Offset(0, 5),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  _items[_toIndex].$2,
                                  size: 28,
                                  color: isDark
                                      ? AppColors.primary
                                      : AppColors.forest,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Area ketuk seluruh item (termasuk labelnya) tertangani
                      // oleh InkWell pada _BarItem di dalam bar.
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BarItem extends StatefulWidget {
  const _BarItem({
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
  State<_BarItem> createState() => _BarItemState();
}

class _BarItemState extends State<_BarItem> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = isDark ? AppColors.primary : AppColors.forest;
    final inactiveColor = isDark ? Colors.white60 : AppColors.textMuted;
    final iconColor = widget.active
        ? activeColor
        : ((_hovered || _pressed) ? activeColor : inactiveColor);

    return Semantics(
      button: true,
      selected: widget.active,
      label: widget.label,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: InkWell(
          onTap: widget.onTap,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          splashColor: AppColors.primary.withValues(alpha: 0.10),
          highlightColor: AppColors.primary.withValues(alpha: 0.05),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Slot ikon di dalam bar: kosong saat aktif (ikonnya ada di
              // lingkaran yang menonjol), outline saat tidak aktif.
              SizedBox(
                height: 26,
                child: widget.active
                    ? const SizedBox.shrink()
                    : AnimatedScale(
                        scale: _pressed ? 0.88 : (_hovered ? 1.1 : 1),
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOut,
                        child: Icon(widget.icon, size: 24, color: iconColor),
                      ),
              ),
              const SizedBox(height: 5),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOut,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: widget.active ? FontWeight.w800 : FontWeight.w500,
                  color: widget.active
                      ? (isDark ? Colors.white : AppColors.primaryText)
                      : inactiveColor,
                ),
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
