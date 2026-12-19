import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_app_bar.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_loading.dart';
import '../../data/report_repository.dart';
import '../../providers/report_provider.dart';

enum _ReportPeriodPreset {
  thisMonth,
  lastMonth,
  custom,
}

class SalesReportScreen extends StatefulWidget {
  const SalesReportScreen({super.key});

  @override
  State<SalesReportScreen> createState() => _SalesReportScreenState();
}

class _SalesReportScreenState extends State<SalesReportScreen> {
  _ReportPeriodPreset _selectedPreset = _ReportPeriodPreset.thisMonth;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ReportProvider>().loadReport();
    });
  }

  Future<void> _selectThisMonth() async {
    setState(() {
      _selectedPreset = _ReportPeriodPreset.thisMonth;
    });
    await context.read<ReportProvider>().setThisMonth();
  }

  Future<void> _selectLastMonth() async {
    setState(() {
      _selectedPreset = _ReportPeriodPreset.lastMonth;
    });
    await context.read<ReportProvider>().setLastMonth();
  }

  Future<void> _selectCustomRange(ReportProvider provider) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final firstDate = DateTime(2024, 1, 1);

    var initialStart = DateTime(
      provider.startDate.year,
      provider.startDate.month,
      provider.startDate.day,
    );
    var initialEnd = DateTime(
      provider.endDate.year,
      provider.endDate.month,
      provider.endDate.day,
    );

    if (initialStart.isBefore(firstDate)) initialStart = firstDate;
    if (initialEnd.isAfter(today)) initialEnd = today;
    if (initialStart.isAfter(initialEnd)) initialStart = initialEnd;

    final picked = await showDateRangePicker(
      context: context,
      firstDate: firstDate,
      lastDate: today,
      initialDateRange: DateTimeRange(start: initialStart, end: initialEnd),
      helpText: 'Pilih Periode Laporan',
      cancelText: 'Batal',
      confirmText: 'Terapkan',
      saveText: 'Terapkan',
    );

    if (picked == null || !mounted) return;

    setState(() {
      _selectedPreset = _ReportPeriodPreset.custom;
    });

    await context.read<ReportProvider>().setPeriod(
          start: picked.start,
          end: picked.end,
        );
  }

  String _formatRupiah(double value) {
    final isNegative = value < 0;
    final rounded = value.abs().round();
    final str = rounded.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < str.length; i++) {
      final posFromEnd = str.length - i;
      buffer.write(str[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buffer.write('.');
      }
    }
    return '${isNegative ? '-' : ''}Rp$buffer';
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final day = date.day.toString().padLeft(2, '0');
    final month = months[date.month - 1];
    return '$day $month ${date.year}';
  }

  String _formatShortDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month';
  }

  String _formatCompactRupiah(double value) {
    final absValue = value.abs();
    if (absValue >= 1000000) {
      final jt = absValue / 1000000;
      final formatted =
          jt == jt.roundToDouble() ? jt.toStringAsFixed(0) : jt.toStringAsFixed(1);
      return '${formatted}jt';
    }
    if (absValue >= 1000) {
      final rb = (absValue / 1000).round();
      return '${rb}rb';
    }
    return absValue.round().toString();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReportProvider>();

    return Scaffold(
      appBar: const AppAppBar(
        title: 'Laporan Penjualan',
        showBackButton: true,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            children: [
              _buildPeriodSection(provider),
              Expanded(
                child: _buildBody(provider),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPeriodSection(ReportProvider provider) {
    final periodText =
        '${_formatDate(provider.startDate)} – ${_formatDate(provider.endDate)}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        AppSpacing.small,
        AppSpacing.pagePadding,
        12,
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(
          bottom: BorderSide(color: AppColors.border),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _PeriodChip(
                  label: 'Bulan Ini',
                  selected: _selectedPreset == _ReportPeriodPreset.thisMonth,
                  onTap: provider.isLoading ? null : _selectThisMonth,
                ),
                const SizedBox(width: AppSpacing.small),
                _PeriodChip(
                  label: 'Bulan Lalu',
                  selected: _selectedPreset == _ReportPeriodPreset.lastMonth,
                  onTap: provider.isLoading ? null : _selectLastMonth,
                ),
                const SizedBox(width: AppSpacing.small),
                _PeriodChip(
                  label: 'Pilih Tanggal',
                  icon: Icons.date_range_outlined,
                  selected: _selectedPreset == _ReportPeriodPreset.custom,
                  onTap: provider.isLoading
                      ? null
                      : () => _selectCustomRange(provider),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.small),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Periode: $periodText',
                  style: AppTextStyles.label,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBody(ReportProvider provider) {
    if (provider.isLoading) {
      return const AppLoading(message: 'Memuat laporan penjualan...');
    }

    if (provider.errorMessage != null) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.large),
          child: AppCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  size: 56,
                  color: AppColors.cancelled,
                ),
                const SizedBox(height: AppSpacing.medium),
                Text(
                  'Gagal Memuat Laporan',
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.small),
                Text(
                  provider.errorMessage!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.large),
                AppButton(
                  label: 'Coba Lagi',
                  icon: Icons.refresh_rounded,
                  onPressed: () {
                    context.read<ReportProvider>().loadReport();
                  },
                ),
              ],
            ),
          ),
        ),
      );
    }

    final report = provider.report;

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => context.read<ReportProvider>().loadReport(),
      child: report.totalTransactions == 0
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppSpacing.pagePadding),
              children: const [
                SizedBox(height: 40),
                AppEmptyState(
                  icon: Icons.bar_chart_outlined,
                  title: 'Belum Ada Transaksi Selesai',
                  message:
                      'Belum ada transaksi berstatus selesai dan lunas '
                      'pada periode yang dipilih.',
                ),
              ],
            )
          : ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppSpacing.pagePadding),
              children: [
                _buildSummarySection(report),
                const SizedBox(height: AppSpacing.medium),
                _buildChartSection(report.dailyRevenue),
                const SizedBox(height: AppSpacing.large),
              ],
            ),
    );
  }

  Widget _buildSummarySection(SalesReportData report) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ringkasan Penjualan',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Laba Kotor',
                style: AppTextStyles.label,
              ),
              const SizedBox(height: 4),
              Text(
                _formatRupiah(report.grossProfit),
                style: AppTextStyles.pageTitle.copyWith(
                  color: report.grossProfit >= 0
                      ? AppColors.completed
                      : AppColors.cancelled,
                ),
              ),
              const SizedBox(height: AppSpacing.medium),
              const Divider(height: 1),
              const SizedBox(height: AppSpacing.medium),
              Row(
                children: [
                  Expanded(
                    child: _SummaryMetricItem(
                      label: 'Total Omzet Barang',
                      value: _formatRupiah(report.totalRevenue),
                      valueColor: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.medium),
                  Expanded(
                    child: _SummaryMetricItem(
                      label: 'Total HPP',
                      value: _formatRupiah(report.totalCost),
                      valueColor: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.receipt_long_outlined,
                      color: AppColors.primary,
                      size: 22,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${report.totalTransactions}',
                      style: AppTextStyles.pageTitle,
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Jumlah Transaksi',
                      style: AppTextStyles.label,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.shopping_bag_outlined,
                      color: AppColors.secondary,
                      size: 22,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${report.totalItemsSold}',
                      style: AppTextStyles.pageTitle,
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Total Barang Terjual',
                      style: AppTextStyles.label,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildChartSection(Map<DateTime, double> dailyRevenue) {
    final sortedEntries = dailyRevenue.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Grafik Penjualan Harian',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        AppCard(
          child: sortedEntries.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.large),
                  child: Center(
                    child: Text(
                      'Belum ada data penjualan harian pada periode ini.',
                      style: AppTextStyles.body,
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : _DailyRevenueChart(
                  entries: sortedEntries,
                  formatShortDate: _formatShortDate,
                  formatCompactRupiah: _formatCompactRupiah,
                  formatFullRupiah: _formatRupiah,
                ),
        ),
      ],
    );
  }
}

class _PeriodChip extends StatelessWidget {
  const _PeriodChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 15,
              color: selected ? Colors.white : AppColors.textPrimary,
            ),
            const SizedBox(width: 6),
          ],
          Text(label),
        ],
      ),
      selected: selected,
      onSelected: onTap == null ? null : (_) => onTap!(),
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.surface,
      side: BorderSide(
        color: selected ? AppColors.primary : AppColors.border,
      ),
      labelStyle: TextStyle(
        fontFamily: AppTextStyles.fontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: selected ? Colors.white : AppColors.textPrimary,
      ),
      showCheckmark: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }
}

class _SummaryMetricItem extends StatelessWidget {
  const _SummaryMetricItem({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.label,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTextStyles.subtitle.copyWith(
            fontWeight: FontWeight.w700,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

class _DailyRevenueChart extends StatelessWidget {
  const _DailyRevenueChart({
    required this.entries,
    required this.formatShortDate,
    required this.formatCompactRupiah,
    required this.formatFullRupiah,
  });

  final List<MapEntry<DateTime, double>> entries;
  final String Function(DateTime date) formatShortDate;
  final String Function(double value) formatCompactRupiah;
  final String Function(double value) formatFullRupiah;

  @override
  Widget build(BuildContext context) {
    final maxRevenue = entries.fold<double>(
      0,
      (max, entry) => entry.value > max ? entry.value : max,
    );
    const maxBarHeight = 140.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: entries.map((entry) {
              final ratio = maxRevenue > 0 ? (entry.value / maxRevenue) : 0.0;
              final barHeight = entry.value > 0
                  ? (ratio * maxBarHeight).clamp(8.0, maxBarHeight)
                  : 4.0;

              return Tooltip(
                message:
                    '${formatShortDate(entry.key)}: ${formatFullRupiah(entry.value)}',
                child: Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: SizedBox(
                    width: 48,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          formatCompactRupiah(entry.value),
                          style: AppTextStyles.label.copyWith(
                            fontSize: 11,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: 24,
                          height: maxBarHeight,
                          alignment: Alignment.bottomCenter,
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Container(
                            width: 24,
                            height: barHeight,
                            decoration: BoxDecoration(
                              color: entry.value > 0
                                  ? AppColors.primary
                                  : AppColors.border,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          formatShortDate(entry.key),
                          style: AppTextStyles.label.copyWith(fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: AppSpacing.medium),
        const Divider(height: 1),
        const SizedBox(height: 12),
        for (var i = 0; i < entries.length; i++) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                formatShortDate(entries[i].key),
                style: AppTextStyles.body,
              ),
              Text(
                formatFullRupiah(entries[i].value),
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (i < entries.length - 1) const SizedBox(height: 8),
        ],
      ],
    );
  }
}

