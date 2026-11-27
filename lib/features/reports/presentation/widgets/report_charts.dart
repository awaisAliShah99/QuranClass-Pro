import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:hifaz_tracker/features/reports/domain/report_models.dart';
import 'package:hifaz_tracker/l10n/app_localizations.dart';

class ReportDoughnutChart extends StatelessWidget {
  const ReportDoughnutChart({
    required this.title,
    required this.slices,
    super.key,
  });

  final String title;
  final List<ReportChartSlice> slices;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localizations = AppLocalizations.of(context)!;
    final total = slices.fold<int>(0, (sum, slice) => sum + slice.value);
    return _ChartCard(
      title: title,
      child: total == 0
          ? const _EmptyChart()
          : Column(
              children: [
                SizedBox(
                  height: 190,
                  child: PieChart(
                    PieChartData(
                      centerSpaceRadius: 48,
                      sectionsSpace: 3,
                      sections: [
                        for (final slice in slices)
                          if (slice.value > 0)
                            PieChartSectionData(
                              value: slice.value.toDouble(),
                              color: _categoryColor(context, slice.category),
                              title: '${slice.value}',
                              radius: 56,
                              titleStyle: theme.textTheme.labelLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    for (final slice in slices)
                      _ChartLegendItem(
                        color: _categoryColor(context, slice.category),
                        label:
                            '${_categoryLabel(localizations, slice.category)} '
                            '${slice.value}',
                      ),
                  ],
                ),
              ],
            ),
    );
  }
}

class ReportBarChart extends StatelessWidget {
  const ReportBarChart({
    required this.title,
    required this.entries,
    required this.categories,
    this.responsiveMonthLabels = false,
    super.key,
  });

  final String title;
  final List<ReportBarEntry> entries;
  final List<ReportChartCategory> categories;
  final bool responsiveMonthLabels;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localizations = AppLocalizations.of(context)!;
    final hasValues = entries.any((entry) => entry.hasData);
    return _ChartCard(
      title: title,
      child: !hasValues
          ? const _EmptyChart()
          : LayoutBuilder(
              builder: (context, constraints) {
                final bottomLabelInterval = responsiveMonthLabels
                    ? _responsiveMonthLabelInterval(
                        constraints.maxWidth,
                        entries.length,
                      )
                    : _labelInterval(entries.length);
                final chartWidth = math.max(
                  constraints.maxWidth,
                  entries.length * (categories.length > 1 ? 28.0 : 44.0),
                );
                final maxValue = entries.fold<double>(
                  0,
                  (current, entry) => math.max(
                    current,
                    entry.values.values.fold<double>(
                      0,
                      (entryMax, value) => math.max(entryMax, value),
                    ),
                  ),
                );
                final interval = maxValue <= 5
                    ? 1.0
                    : (maxValue / 4).ceilToDouble();
                return Column(
                  children: [
                    if (categories.length > 1)
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 14,
                        runSpacing: 8,
                        children: [
                          for (final category in categories)
                            _ChartLegendItem(
                              color: _categoryColor(context, category),
                              label: _categoryLabel(localizations, category),
                            ),
                        ],
                      ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        width: chartWidth,
                        height: 220,
                        child: BarChart(
                          BarChartData(
                            minY: 0,
                            maxY: maxValue == 0 ? 1 : maxValue * 1.18,
                            barGroups: [
                              for (
                                var index = 0;
                                index < entries.length;
                                index++
                              )
                                BarChartGroupData(
                                  x: index,
                                  barsSpace: 2,
                                  barRods: [
                                    for (final category in categories)
                                      BarChartRodData(
                                        toY:
                                            entries[index].values[category] ??
                                            0,
                                        color: _categoryColor(
                                          context,
                                          category,
                                        ),
                                        width: categories.length > 1 ? 7 : 18,
                                        borderRadius: BorderRadius.circular(3),
                                      ),
                                  ],
                                ),
                            ],
                            gridData: FlGridData(
                              show: true,
                              drawVerticalLine: false,
                              horizontalInterval: interval,
                            ),
                            borderData: FlBorderData(show: false),
                            titlesData: FlTitlesData(
                              topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 34,
                                  interval: interval,
                                  getTitlesWidget: (value, meta) => Text(
                                    value.toInt().toString(),
                                    style: theme.textTheme.labelSmall,
                                  ),
                                ),
                              ),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: responsiveMonthLabels ? 38 : 34,
                                  interval: bottomLabelInterval,
                                  getTitlesWidget: (value, meta) {
                                    final index = value.toInt();
                                    if (index < 0 || index >= entries.length) {
                                      return const SizedBox.shrink();
                                    }
                                    if (responsiveMonthLabels &&
                                        index % bottomLabelInterval.toInt() !=
                                            0) {
                                      return const SizedBox.shrink();
                                    }
                                    final label = responsiveMonthLabels
                                        ? entries[index].label.split(' ').first
                                        : entries[index].label;
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: Text(
                                        label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: responsiveMonthLabels
                                            ? theme.textTheme.labelSmall
                                                  ?.copyWith(fontSize: 10)
                                            : theme.textTheme.labelSmall,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}

class ReportLineChart extends StatelessWidget {
  const ReportLineChart({
    required this.title,
    required this.entries,
    super.key,
  });

  final String title;
  final List<ReportLineEntry> entries;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasValues = entries.any((entry) => entry.value != null);
    return _ChartCard(
      title: title,
      child: !hasValues
          ? const _EmptyChart()
          : LayoutBuilder(
              builder: (context, constraints) {
                final chartWidth = math.max(constraints.maxWidth, 520.0);
                final spots = <FlSpot>[];
                for (var index = 0; index < entries.length; index++) {
                  final value = entries[index].value;
                  spots.add(
                    value == null
                        ? FlSpot.nullSpot
                        : FlSpot(index.toDouble(), value),
                  );
                }
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: chartWidth,
                    height: 220,
                    child: LineChart(
                      LineChartData(
                        minY: 0,
                        maxY: 100,
                        minX: 0,
                        maxX: math.max(1, entries.length - 1).toDouble(),
                        lineBarsData: [
                          LineChartBarData(
                            spots: spots,
                            isCurved: true,
                            color: theme.colorScheme.primary,
                            barWidth: 3,
                            isStrokeCapRound: true,
                            dotData: const FlDotData(show: true),
                            belowBarData: BarAreaData(
                              show: true,
                              color: theme.colorScheme.primary.withValues(
                                alpha: 0.12,
                              ),
                            ),
                          ),
                        ],
                        gridData: const FlGridData(
                          show: true,
                          drawVerticalLine: false,
                        ),
                        borderData: FlBorderData(show: false),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 36,
                              interval: 25,
                              getTitlesWidget: (value, meta) => Text(
                                '${value.toInt()}%',
                                style: theme.textTheme.labelSmall,
                              ),
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 36,
                              interval: _labelInterval(entries.length),
                              getTitlesWidget: (value, meta) {
                                final index = value.toInt();
                                if (index < 0 || index >= entries.length) {
                                  return const SizedBox.shrink();
                                }
                                return Padding(
                                  padding: const EdgeInsets.only(top: 7),
                                  child: Text(
                                    entries[index].label,
                                    style: theme.textTheme.labelSmall,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _EmptyChart extends StatelessWidget {
  const _EmptyChart();

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return SizedBox(
      height: 120,
      child: Center(
        child: Text(
          localizations.noChartData,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface
                .withValues(alpha: 0.7),
          ),
        ),
      ),
    );
  }
}

class _ChartLegendItem extends StatelessWidget {
  const _ChartLegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

Color _categoryColor(BuildContext context, ReportChartCategory category) {
  final colors = Theme.of(context).colorScheme;
  return switch (category) {
    ReportChartCategory.present ||
    ReportChartCategory.paid ||
    ReportChartCategory.attendancePercentage => colors.primary,
    ReportChartCategory.absent || ReportChartCategory.unpaid => colors.error,
    ReportChartCategory.leave => Colors.amber.shade700,
  };
}

String _categoryLabel(
  AppLocalizations localizations,
  ReportChartCategory category,
) => switch (category) {
  ReportChartCategory.present => localizations.present,
  ReportChartCategory.absent => localizations.absent,
  ReportChartCategory.leave => localizations.leave,
  ReportChartCategory.paid => localizations.paid,
  ReportChartCategory.unpaid => localizations.unpaid,
  ReportChartCategory.attendancePercentage => localizations.attendancePercent,
};

double _labelInterval(int length) =>
    math.max(1, (length / 7).ceil()).toDouble();

double _responsiveMonthLabelInterval(double availableWidth, int length) {
  const minimumLabelSpacing = 32.0;
  final maximumVisibleLabels = math.max(
    1,
    (availableWidth / minimumLabelSpacing).floor(),
  );
  return math.max(1, (length / maximumVisibleLabels).ceil()).toDouble();
}
