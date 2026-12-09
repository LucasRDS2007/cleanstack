import 'package:cleanstack/features/backlog/models/debt_model.dart';
import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Cabeçalho de uma faixa: nome, intervalo de pontuação e total de itens.
class PriorityGroupHeader extends StatelessWidget {
  const PriorityGroupHeader({
    super.key,
    required this.priority,
    required this.count,
  });

  final DebtPriority priority;
  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final items = count == 1 ? '1 item' : '$count itens';

    return MergeSemantics(
      child: Semantics(
        header: true,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: ShapeDecoration(
                color: colors.priorityColor(priority.minScore),
                shape: const StadiumBorder(),
              ),
              child: Text(
                priority.label,
                style: textTheme.labelMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${priority.minScore}–${priority.maxScore} · $items',
                style: textTheme.bodySmall?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
