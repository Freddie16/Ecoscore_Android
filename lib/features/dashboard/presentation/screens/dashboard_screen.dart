import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/dashboard_provider.dart';
import '../../data/models/dashboard_model.dart';
import '../../../../shared/widgets/stat_card.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../../shared/widgets/eco_score_ring.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(dashboardStatsProvider);
    final user = ref.watch(authStateProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user?.businessName ?? 'Dashboard',
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            Text('EcoScore.AI Dashboard',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppColors.primary)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, size: 20),
            onPressed: () => ref.invalidate(dashboardStatsProvider),
          ),
        ],
      ),
      body: statsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (err, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: AppColors.error, size: 48),
              const SizedBox(height: 16),
              Text(err.toString(),
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(dashboardStatsProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (stats) => RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: AppColors.surface,
          onRefresh: () async => ref.invalidate(dashboardStatsProvider),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!stats.hasData)
                  _NoDataBanner(),
                const SizedBox(height: 16),

                // ── EcoScore Ring ─────────────────────────────────────
                Center(child: EcoScoreRing(score: stats.ecoScore)),
                const SizedBox(height: 24),

                // ── KPI Cards ─────────────────────────────────────────
                const SectionHeader(title: 'Key Metrics'),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.4,
                  children: [
                    StatCard(
                      label: 'Carbon Footprint',
                      value: stats.carbonFootprint > 0
                          ? '${stats.carbonFootprint.toStringAsFixed(1)} tCO2e'
                          : '—',
                      icon: Icons.co2,
                      iconColor: AppColors.warning,
                    ),
                    StatCard(
                      label: 'Social Parity',
                      value: stats.socialParity != null
                          ? '${stats.socialParity!.toStringAsFixed(0)}%'
                          : '—',
                      icon: Icons.people,
                      iconColor: AppColors.info,
                    ),
                    StatCard(
                      label: 'Statutory Compliance',
                      value: stats.statutoryCompliance != null
                          ? '${stats.statutoryCompliance!.toStringAsFixed(0)}%'
                          : '—',
                      icon: Icons.gavel,
                      iconColor: AppColors.primary,
                    ),
                    StatCard(
                      label: 'Suppliers',
                      value: stats.suppliersCount.toString(),
                      icon: Icons.business,
                      iconColor: AppColors.primaryLight,
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // ── Emission Chart ────────────────────────────────────
                if (stats.emissionData.isNotEmpty) ...[
                  const SectionHeader(title: 'Emission Trend'),
                  const SizedBox(height: 12),
                  _EmissionChart(data: stats.emissionData),
                  const SizedBox(height: 24),
                ],

                // ── Recent Ledger ─────────────────────────────────────
                if (stats.recentLedger.isNotEmpty) ...[
                  const SectionHeader(title: 'Recent Activity'),
                  const SizedBox(height: 12),
                  _LedgerList(entries: stats.recentLedger),
                ],

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NoDataBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: AppColors.primary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Add suppliers and run an ESG audit to see your real metrics.',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmissionChart extends StatelessWidget {
  final List<EmissionDataPoint> data;
  const _EmissionChart({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) => const FlLine(
              color: AppColors.border,
              strokeWidth: 1,
            ),
          ),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 36,
                getTitlesWidget: (v, _) => Text(
                  v.toInt().toString(),
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, _) {
                  final idx = v.toInt();
                  if (idx < 0 || idx >= data.length) return const SizedBox();
                  return Text(
                    data[idx].month,
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
                  );
                },
              ),
            ),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: data.asMap().entries
                  .map((e) => FlSpot(e.key.toDouble(), e.value.scope1 + e.value.scope2))
                  .toList(),
              isCurved: true,
              color: AppColors.primary,
              barWidth: 2,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: AppColors.primary.withOpacity(0.1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LedgerList extends StatelessWidget {
  final List<LedgerEntry> entries;
  const _LedgerList({required this.entries});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,##0', 'en_KE');
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: entries.map((e) {
          final isCredit = e.type == 'credit';
          return ListTile(
            dense: true,
            leading: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isCredit
                    ? AppColors.primary.withOpacity(0.1)
                    : AppColors.warning.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                isCredit ? Icons.arrow_downward : Icons.arrow_upward,
                color: isCredit ? AppColors.primary : AppColors.warning,
                size: 16,
              ),
            ),
            title: Text(e.name, style: Theme.of(context).textTheme.titleMedium),
            subtitle: Text(e.date, style: Theme.of(context).textTheme.bodySmall),
            trailing: Text(
              '${isCredit ? '+' : '-'} KES ${fmt.format(e.amount)}',
              style: TextStyle(
                color: isCredit ? AppColors.primary : AppColors.textSecondary,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
