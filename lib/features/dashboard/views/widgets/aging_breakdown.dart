import 'dart:math';

import 'package:cleanstack/features/dashboard/models/dashboard_model.dart';
import 'package:cleanstack/features/dashboard/views/widgets/priority_bar.dart';
import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// "Tempo parado": uma barra por faixa de dias e as abertas mais antigas.
class AgingBreakdown extends StatelessWidget {
  const AgingBreakdown({
    super.key,
    required this.buckets,
    required this.oldest,
  });

  final List<AgeBucket> buckets;
  final List<AgingDebt> oldest;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final highest = buckets.fold(0, (top, bucket) => max(top, bucket.count));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Table(
          columnWidths: const {
            0: IntrinsicColumnWidth(),
            1: FlexColumnWidth(),
            2: IntrinsicColumnWidth(),
          },
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            for (final bucket in buckets)
              TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0, 5, 12, 5),
                    child: Text(
                      bucket.label,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  PriorityBar(
                    counts: bucket.byPriority,
                    fraction: highest == 0 ? 0 : bucket.count / highest,
                    height: 14,
                    showTrack: true,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: Text(
                      '${bucket.count}',
                      textAlign: TextAlign.end,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
        if (oldest.isNotEmpty) ...[
          const SizedBox(height: 12),
          Divider(height: 1, thickness: 1, color: colors.border),
          const SizedBox(height: 12),
          Text(
            'Mais antigas sem solução',
            style: textTheme.bodyMedium?.copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          for (final item in oldest) ...[
            const SizedBox(height: 10),
            _OldestRow(item: item),
          ],
        ],
      ],
    );
  }
}

class _OldestRow extends StatelessWidget {
  const _OldestRow({required this.item});

  final AgingDebt item;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final debt = item.debt;
    final days = Text(
      '${item.days} dias',
      style: textTheme.bodyMedium?.copyWith(
        color: colors.textPrimary,
        fontWeight: FontWeight.w800,
      ),
    );
    final title = Text(
      debt.title,
      style: textTheme.bodyMedium?.copyWith(
        color: colors.textPrimary,
        fontWeight: FontWeight.w700,
      ),
    );
    // Com pouco espaço, os dias descem para baixo do título.
    final isCompact =
        MediaQuery.sizeOf(context).width /
            MediaQuery.textScalerOf(context).scale(1) <
        300;

    return Semantics(
      label:
          '${debt.title}, score ${debt.score}, '
          'parada há ${item.days} dias',
      excludeSemantics: true,
      child: Row(
        children: [
          Container(
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            padding: const EdgeInsets.all(4),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.priorityColor(debt.score),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${debt.score}',
              style: textTheme.titleSmall?.copyWith(
                color: colors.onPriorityColor(debt.score),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: isCompact
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [title, days],
                  )
                : title,
          ),
          if (!isCompact) ...[const SizedBox(width: 12), days],
        ],
      ),
    );
  }
}
