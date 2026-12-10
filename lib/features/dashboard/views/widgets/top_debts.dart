import 'package:cleanstack/features/backlog/models/debt_model.dart';
import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// "Tratar primeiro": as abertas de maior score, com sistema, tipo e
/// responsável.
class TopDebts extends StatelessWidget {
  const TopDebts({super.key, required this.debts});

  final List<DebtModel> debts;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    if (debts.isEmpty) {
      return Text(
        'Nenhuma dívida aberta.',
        style: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, debt) in debts.indexed) ...[
          if (index > 0)
            Divider(height: 20, thickness: 1, color: colors.border),
          _Row(debt: debt),
        ],
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.debt});

  final DebtModel debt;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final details = [debt.system, debt.type, ?debt.assignee?.name].join(' · ');

    return Semantics(
      label: '${debt.title}, score ${debt.score}, $details',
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  debt.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  details,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
