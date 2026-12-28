import 'dart:async';

import 'package:flutter/material.dart';

import '../app/app_theme.dart';

/// Jenis pesan toast — menentukan ikon & warna aksen.
enum AppToastType { success, info, warning, error }

/// Toast melayang di atas layar (bukan [SnackBar] bawaan).
///
/// Desain: kartu gradien forest (`gradientSantri`) seperti hero aplikasi,
/// ikon dalam kotak lembut berwarna pastel per jenis, tombol tutup,
/// animasi turun perlahan, dan bar progres tipis di bawah yang habis
/// bersama durasi tampil. Muncul di atas (bukan bawah) agar tidak
/// tertutup bottom bar melayang. Satu toast aktif dalam satu waktu —
/// toast baru menggantikan yang lama.
///
/// Pakai lewat helper singkat:
/// - `AppToast.success(context, title: 'Berhasil', message: '...')`
/// - `AppToast.info(context, title: 'Info', message: '...')`
/// - `AppToast.warning(...)` / `AppToast.error(...)`
/// - `AppToast.show(context, type: ..., title: ..., message: ...)`
class AppToast {
  AppToast._();

  static OverlayEntry? _entry;
  static GlobalKey<_AppToastOverlayState>? _key;

  static void show(
    BuildContext context, {
    required String title,
    String? message,
    AppToastType type = AppToastType.info,
    Duration duration = const Duration(seconds: 4),
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    // Ganti toast yang sedang tampil (animasi keluar singkat).
    _key?.currentState?.dismiss();

    final key = GlobalKey<_AppToastOverlayState>();
    _key = key;
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => _AppToastOverlay(
        key: key,
        title: title,
        message: message,
        type: type,
        duration: duration,
        actionLabel: actionLabel,
        onAction: onAction,
        onDismissed: () {
          if (_entry == entry) {
            _entry = null;
            _key = null;
          }
          if (entry.mounted) entry.remove();
        },
      ),
    );
    _entry = entry;
    Overlay.of(context, rootOverlay: true).insert(entry);
  }

  static void success(
    BuildContext context, {
    required String title,
    String? message,
    Duration duration = const Duration(seconds: 4),
    String? actionLabel,
    VoidCallback? onAction,
  }) => show(
    context,
    title: title,
    message: message,
    type: AppToastType.success,
    duration: duration,
    actionLabel: actionLabel,
    onAction: onAction,
  );

  static void info(
    BuildContext context, {
    required String title,
    String? message,
    Duration duration = const Duration(seconds: 4),
    String? actionLabel,
    VoidCallback? onAction,
  }) => show(
    context,
    title: title,
    message: message,
    type: AppToastType.info,
    duration: duration,
    actionLabel: actionLabel,
    onAction: onAction,
  );

  static void warning(
    BuildContext context, {
    required String title,
    String? message,
    Duration duration = const Duration(seconds: 4),
    String? actionLabel,
    VoidCallback? onAction,
  }) => show(
    context,
    title: title,
    message: message,
    type: AppToastType.warning,
    duration: duration,
    actionLabel: actionLabel,
    onAction: onAction,
  );

  static void error(
    BuildContext context, {
    required String title,
    String? message,
    Duration duration = const Duration(seconds: 5),
    String? actionLabel,
    VoidCallback? onAction,
  }) => show(
    context,
    title: title,
    message: message,
    type: AppToastType.error,
    duration: duration,
    actionLabel: actionLabel,
    onAction: onAction,
  );

  /// Sembunyikan toast yang sedang tampil (jika ada).
  static void hide() => _key?.currentState?.dismiss();
}

/// Overlay melayang pembungkus toast: menempatkan kartu di atas tengah,
/// margin 16, lebar maksimum 480 agar tetap nyaman di tablet/desktop.
class _AppToastOverlay extends StatefulWidget {
  const _AppToastOverlay({
    super.key,
    required this.title,
    required this.message,
    required this.type,
    required this.duration,
    required this.actionLabel,
    required this.onAction,
    required this.onDismissed,
  });

  final String title;
  final String? message;
  final AppToastType type;
  final Duration duration;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback onDismissed;

  @override
  State<_AppToastOverlay> createState() => _AppToastOverlayState();
}

class _AppToastOverlayState extends State<_AppToastOverlay>
    with TickerProviderStateMixin {
  late final AnimationController _enter;
  late final AnimationController _progress;
  Timer? _timer;
  bool _exiting = false;

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _progress = AnimationController(vsync: this, duration: widget.duration);
    _progress.forward();
    _enter.forward();
    _timer = Timer(widget.duration, dismiss);
  }

  /// Tutup dengan animasi keluar, lalu lepas dari overlay.
  /// Dipanggil timer habis, tombol tutup, swipe ke atas, atau
  /// saat toast lain menggantikannya.
  Future<void> dismiss() async {
    if (_exiting || !mounted) return;
    _exiting = true;
    _timer?.cancel();
    _progress.stop();
    if (MediaQuery.disableAnimationsOf(context)) {
      widget.onDismissed();
      return;
    }
    await _enter.reverse();
    if (mounted) widget.onDismissed();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _enter.dispose();
    _progress.dispose();
    super.dispose();
  }

  (IconData, Color) get _config => switch (widget.type) {
    AppToastType.success => (Icons.check_rounded, AppColors.limeAccent),
    AppToastType.info => (Icons.info_outline_rounded, AppColors.infoLight),
    AppToastType.warning => (
      Icons.warning_amber_rounded,
      AppColors.warningLight,
    ),
    AppToastType.error => (
      Icons.error_outline_rounded,
      AppColors.dangerLight,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final (icon, accent) = _config;
    final topInset = MediaQuery.paddingOf(context).top;
    final curve = CurvedAnimation(parent: _enter, curve: Curves.easeOutBack);
    final fade = CurvedAnimation(parent: _enter, curve: Curves.easeOut);

    return Positioned(
      top: topInset + 12,
      left: 16,
      right: 16,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: AnimatedBuilder(
            animation: _enter,
            child: _buildCard(context, icon, accent),
            builder: (context, child) => Opacity(
              opacity: fade.value.clamp(0, 1),
              child: Transform.translate(
                offset: Offset(0, (1 - curve.value) * -24),
                child: Transform.scale(
                  scale: 0.96 + 0.04 * curve.value,
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCard(BuildContext context, IconData icon, Color accent) {
    return Semantics(
      container: true,
      liveRegion: true,
      label: [widget.title, if (widget.message != null) widget.message!]
          .join('. '),
      child: GestureDetector(
        onVerticalDragEnd: (details) {
          if ((details.primaryVelocity ?? 0) < -250) dismiss();
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: DecoratedBox(
            decoration: const BoxDecoration(gradient: AppColors.gradientSantri),
            child: Stack(
              children: [
                // Ornamen lingkaran samar di pojok kanan atas — senada
                // dengan kartu hero bergaya geometris di aplikasi.
                Positioned(
                  right: -34,
                  top: -44,
                  child: IgnorePointer(
                    child: Container(
                      width: 128,
                      height: 128,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.10),
                          width: 10,
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 10, 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Ikon dalam kotak lembut pastel per jenis pesan.
                      Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: accent,
                          borderRadius: BorderRadius.circular(13),
                          boxShadow: [
                            BoxShadow(
                              color: accent.withValues(alpha: 0.35),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Icon(
                          icon,
                          size: 22,
                          color: AppColors.deepGreen,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.title,
                              style: const TextStyle(
                                fontFamily: appFontFamily,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                height: 1.25,
                                decoration: TextDecoration.none,
                              ),
                            ),
                            if (widget.message != null) ...[
                              const SizedBox(height: 3),
                              Text(
                                widget.message!,
                                style: TextStyle(
                                  fontFamily: appFontFamily,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.white.withValues(alpha: 0.82),
                                  height: 1.4,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ],
                            if (widget.actionLabel != null) ...[
                              const SizedBox(height: 10),
                              InkWell(
                                onTap: () {
                                  dismiss();
                                  widget.onAction?.call();
                                },
                                borderRadius: BorderRadius.circular(
                                  AppRadius.pill,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.pill,
                                    ),
                                  ),
                                  child: Text(
                                    widget.actionLabel!,
                                    style: const TextStyle(
                                      fontFamily: appFontFamily,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.limeAccent,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: dismiss,
                        iconSize: 18,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                        splashRadius: 16,
                        icon: Icon(
                          Icons.close_rounded,
                          color: Colors.white.withValues(alpha: 0.65),
                        ),
                        tooltip: 'Tutup',
                      ),
                    ],
                  ),
                ),
                // Bar progres: habis seiring durasi tampil toast.
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: AnimatedBuilder(
                    animation: _progress,
                    builder: (context, _) => LinearProgressIndicator(
                      value: 1 - _progress.value,
                      minHeight: 3,
                      backgroundColor: Colors.white.withValues(alpha: 0.08),
                      valueColor: AlwaysStoppedAnimation(accent),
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
