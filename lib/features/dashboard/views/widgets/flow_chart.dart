import 'dart:math';

import 'package:cleanstack/features/dashboard/models/dashboard_model.dart';
import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:cleanstack/shared/utils.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

/// Colunas de criadas e resolvidas por mês, com a legenda embaixo.
class FlowChart extends StatelessWidget {
  const FlowChart({super.key, required this.months});

  final List<MonthFlow> months;

  static String monthLabel(DateTime month) =>
      Utils.capitalize(Utils.dataFmt(month, 'MMM').replaceAll('.', ''));

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final created = colors.textPrimary;
    final resolved = colors.secondary;
    final highest = months.fold(
      0,
      (top, month) => max(top, max(month.created, month.resolved)),
    );
    final labelStyle = textTheme.bodySmall?.copyWith(
      color: colors.textSecondary,
    );
    final valueStyle = textTheme.bodySmall?.copyWith(
      color: colors.textPrimary,
      fontWeight: FontWeight.w800,
    );
    final labelHeight = MediaQuery.textScalerOf(context).scale(42);

    BarChartRodData rod(int value, Color color) => BarChartRodData(
      toY: value.toDouble(),
      color: color,
      width: 14,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: months
              .map(
                (m) =>
                    '${monthLabel(m.month)}: ${m.created} criadas, '
                    '${m.resolved} resolvidas',
              )
              .join('; '),
          excludeSemantics: true,
          child: SizedBox(
            height: 170 + labelHeight,
            child: BarChart(
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 250),
              BarChartData(
                maxY: max(1, highest).toDouble() * 1.1,
                alignment: BarChartAlignment.spaceAround,
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(
                  show: true,
                  border: Border(bottom: BorderSide(color: colors.border)),
                ),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => colors.textPrimary,
                    tooltipBorderRadius: BorderRadius.circular(8),
                    getTooltipItem: (group, _, rod, rodIndex) {
                      final month = months[group.x];
                      return BarTooltipItem(
                        '${monthLabel(month.month)}\n'
                        '${rodIndex == 0 ? 'Criadas' : 'Resolvidas'}: '
                        '${rod.toY.toInt()}',
                        TextStyle(
                          color: colors.surface,
                          fontWeight: FontWeight.w700,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  topTitles: const AxisTitles(),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: labelHeight,
                      getTitlesWidget: (value, meta) {
                        final month = months[value.toInt()];
                        return SideTitleWidget(
                          meta: meta,
                          space: 6,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(monthLabel(month.month), style: labelStyle),
                              Text(
                                '${month.created}/${month.resolved}',
                                style: valueStyle,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: [
                  for (final (index, month) in months.indexed)
                    BarChartGroupData(
                      x: index,
                      barsSpace: 4,
                      barRods: [
                        rod(month.created, created),
                        rod(month.resolved, resolved),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ExcludeSemantics(
          child: Wrap(
            spacing: 16,
            runSpacing: 6,
            children: [
              _LegendItem(color: created, label: 'Criadas'),
              _LegendItem(color: resolved, label: 'Resolvidas'),
            ],
          ),
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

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
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.of(context).textSecondary,
          ),
        ),
      ],
    );
  }
}
