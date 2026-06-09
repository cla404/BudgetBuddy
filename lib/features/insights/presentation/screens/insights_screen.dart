import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/dashboard_refresh.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/entities/insights.dart';
import '../providers/insights_notifier.dart';

class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key});

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(insightsNotifierProvider);
    final currency = NumberFormat.currency(symbol: '\$');

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => refreshInsightsDashboard(ref.read, silent: false),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        children: [
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.cardBorderColor),
            ),
            child: SegmentedButton<InsightsPeriod>(
              segments: const [
                ButtonSegment(value: InsightsPeriod.week, label: Text('This Week')),
                ButtonSegment(value: InsightsPeriod.month, label: Text('This Month')),
              ],
              selected: {state.period},
              onSelectionChanged: (selected) {
                ref.read(insightsNotifierProvider.notifier).loadInsights(period: selected.first);
              },
            ),
          ),
          const SizedBox(height: 20),
          if (state.isLoading)
            const LoadingState()
          else if (state.error != null)
            EmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Could not load insights',
              subtitle: state.error!,
            )
          else if (state.summary != null) ...[
            _SummaryCard(summary: state.summary!, currency: currency),
            if (state.summary!.categoryBreakdown.isNotEmpty) ...[
              const SizedBox(height: 24),
              const SectionHeader(title: 'By Category'),
              AppCard(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  height: 220,
                  child: _CategoryPieChart(breakdown: state.summary!.categoryBreakdown),
                ),
              ),
              const SizedBox(height: 12),
              ...state.summary!.categoryBreakdown.map(
                (c) => _CategoryLegendItem(item: c, currency: currency),
              ),
            ],
            if (state.summary!.dailyTrend.isNotEmpty) ...[
              const SizedBox(height: 24),
              const SectionHeader(title: 'Spending Trend'),
              AppCard(
                padding: const EdgeInsets.fromLTRB(8, 20, 16, 12),
                child: SizedBox(
                  height: 180,
                  child: _TrendChart(trend: state.summary!.dailyTrend),
                ),
              ),
            ],
            if (state.summary!.budgetAlerts.any((b) => b.isOverBudget)) ...[
              const SizedBox(height: 24),
              const SectionHeader(title: 'Budget Alerts'),
              ...state.summary!.budgetAlerts.where((b) => b.isOverBudget).map(
                    (alert) => AppCard(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEF4444).withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.warning_amber_rounded,
                              color: Color(0xFFEF4444),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${alert.category} over budget',
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                                Text(
                                  '${currency.format(alert.spent)} of ${currency.format(alert.limit)}',
                                  style: TextStyle(
                                    color: context.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
            ],
            if (state.summary!.narrativeInsights.isNotEmpty) ...[
              const SizedBox(height: 24),
              const SectionHeader(title: 'Smart Insights'),
              ...state.summary!.narrativeInsights.map(
                (insight) => AppCard(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.auto_awesome_rounded,
                          color: AppColors.primary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          insight,
                          style: const TextStyle(height: 1.45),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.summary, required this.currency});
  final InsightsSummary summary;
  final NumberFormat currency;

  @override
  Widget build(BuildContext context) {
    final isUp = summary.changePercent >= 0;
    final changeColor = isUp ? const Color(0xFFEF4444) : AppColors.primary;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total Spent',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: context.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            currency.format(summary.periodTotal),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _StatChip(
                icon: isUp ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                label: '${summary.changePercent.abs()}% vs last ${summary.period.name}',
                color: changeColor,
              ),
              _StatChip(
                icon: Icons.calendar_today_rounded,
                label: 'Avg ${currency.format(summary.averageDailySpend)}/day',
                color: AppColors.primary,
              ),
              if (summary.topCategory != null)
                _StatChip(
                  icon: Icons.category_rounded,
                  label: 'Top: ${summary.topCategory!.name}',
                  color: AppColors.primaryDark,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _CategoryLegendItem extends StatelessWidget {
  const _CategoryLegendItem({required this.item, required this.currency});
  final CategoryBreakdown item;
  final NumberFormat currency;

  @override
  Widget build(BuildContext context) {
    final color = Color(int.parse(item.color.replaceFirst('#', '0xFF')));

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(item.name, style: const TextStyle(fontWeight: FontWeight.w500))),
          Text(
            currency.format(item.amount),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(width: 8),
          Text(
            '${item.percent.toStringAsFixed(0)}%',
            style: TextStyle(color: context.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _CategoryPieChart extends StatelessWidget {
  const _CategoryPieChart({required this.breakdown});
  final List<CategoryBreakdown> breakdown;

  @override
  Widget build(BuildContext context) {
    return PieChart(
      PieChartData(
        sections: breakdown.map((c) {
          return PieChartSectionData(
            value: c.amount,
            title: '${c.percent.toStringAsFixed(0)}%',
            color: Color(int.parse(c.color.replaceFirst('#', '0xFF'))),
            radius: 70,
            titleStyle: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          );
        }).toList(),
        sectionsSpace: 3,
        centerSpaceRadius: 40,
      ),
    );
  }
}

class _TrendChart extends StatelessWidget {
  const _TrendChart({required this.trend});
  final List<DailyTrendPoint> trend;

  @override
  Widget build(BuildContext context) {
    if (trend.isEmpty) return const SizedBox.shrink();

    final maxY = trend.map((t) => t.total).reduce((a, b) => a > b ? a : b);
    final surfaceColor = Theme.of(context).colorScheme.surface;

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: maxY > 0 ? maxY / 4 : 1,
          getDrawingHorizontalLine: (value) => FlLine(
            color: context.subtleFillColor,
            strokeWidth: 1,
          ),
        ),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        minY: 0,
        maxY: maxY * 1.2,
        lineBarsData: [
          LineChartBarData(
            spots: trend.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.total)).toList(),
            isCurved: true,
            color: AppColors.primary,
            barWidth: 3,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, bar, index) => FlDotCirclePainter(
                radius: 4,
                color: surfaceColor,
                strokeWidth: 2,
                strokeColor: AppColors.primary,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.primary.withValues(alpha: 0.25),
                  AppColors.primary.withValues(alpha: 0.02),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
