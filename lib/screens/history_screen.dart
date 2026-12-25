import 'package:flutter/material.dart';

import '../app/app_theme.dart';
import '../data/dummy_data.dart';
import '../widgets/common_widgets.dart';

enum _Filter { semua, lunas, menunggu }

extension on _Filter {
  String get label => switch (this) {
    _Filter.semua => 'Semua',
    _Filter.lunas => 'Lunas',
    _Filter.menunggu => 'Menunggu',
  };
}

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  _Filter _filter = _Filter.semua;

  List<RiwayatPembayaran> get _filtered => switch (_filter) {
    _Filter.semua => riwayatContoh,
    _Filter.lunas =>
      riwayatContoh.where((r) => r.status == StatusPembayaran.lunas).toList(),
    _Filter.menunggu =>
      riwayatContoh
          .where((r) => r.status == StatusPembayaran.menunggu)
          .toList(),
  };

  int _countFor(_Filter filter) => switch (filter) {
    _Filter.semua => riwayatContoh.length,
    _Filter.lunas =>
      riwayatContoh.where((r) => r.status == StatusPembayaran.lunas).length,
    _Filter.menunggu =>
      riwayatContoh.where((r) => r.status == StatusPembayaran.menunggu).length,
  };

  int get _totalLunas => riwayatContoh
      .where((r) => r.status == StatusPembayaran.lunas)
      .fold(0, (sum, r) => sum + r.nominal);

  @override
  Widget build(BuildContext context) {
    final items = _filtered;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.cardLargePadding),
          decoration: BoxDecoration(
            gradient: AppColors.gradientSantri,
            borderRadius: BorderRadius.circular(AppRadius.large),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryDeep.withValues(alpha: 0.25),
                blurRadius: 24,
                spreadRadius: -8,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.20),
                  ),
                ),
                child: const Icon(
                  Icons.verified_outlined,
                  color: AppColors.lime,
                  size: 23,
                ),
              ),
              const SizedBox(width: AppSpacing.itemGap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total sudah dibayar',
                      style: TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatRupiah(_totalLunas),
                      style: Theme.of(
                        context,
                      ).textTheme.headlineSmall?.copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.cardPadding),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final filter in _Filter.values)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.smallGap),
                  child: ChoiceChip(
                    label: Text('${filter.label} (${_countFor(filter)})'),
                    selected: _filter == filter,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _filter = filter),
                    selectedColor: AppColors.primary,
                    side: BorderSide(
                      color: _filter == filter
                          ? Colors.transparent
                          : Theme.of(context).colorScheme.outlineVariant,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    labelStyle: TextStyle(
                      color: _filter == filter
                          ? Colors.white
                          : (isDark ? Colors.white : AppColors.textDark),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.cardPadding),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 48),
            child: Column(
              children: [
                Icon(
                  Icons.receipt_long_outlined,
                  size: 48,
                  color: mutedTextColor(context),
                ),
                const SizedBox(height: AppSpacing.itemGap),
                const Text('Belum ada riwayat pada filter ini'),
              ],
            ),
          )
        else
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  _BarisRiwayat(item: items[i]),
                  if (i != items.length - 1)
                    Divider(
                      height: 1,
                      indent: 72,
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _BarisRiwayat extends StatelessWidget {
  const _BarisRiwayat({required this.item});

  final RiwayatPembayaran item;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lunas = item.status == StatusPembayaran.lunas;
    final warnaStatus = lunas ? AppColors.success : AppColors.warning;
    final warnaTeks = lunas ? AppColors.successText : AppColors.warningText;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.cardPadding,
        vertical: AppSpacing.itemGap,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isDark
                  ? warnaStatus.withValues(alpha: 0.18)
                  : (lunas ? AppColors.successBg : AppColors.warningBg),
              borderRadius: BorderRadius.circular(AppRadius.medium),
            ),
            child: Icon(
              lunas ? Icons.check : Icons.schedule,
              color: isDark ? warnaStatus : warnaTeks,
            ),
          ),
          const SizedBox(width: AppSpacing.itemGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.tanggal} • ${item.metode}',
                  style: TextStyle(color: mutedTextColor(context)),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.itemGap),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatRupiah(item.nominal),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppSpacing.tinyGap),
              StatusChip(status: item.status),
            ],
          ),
        ],
      ),
    );
  }
}
