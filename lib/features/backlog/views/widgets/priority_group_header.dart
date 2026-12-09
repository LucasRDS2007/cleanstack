import 'package:cleanstack/features/backlog/models/debt_model.dart';
import 'package:cleanstack/features/backlog/views/widgets/debt_colors.dart';
import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Cabeçalho de um grupo: nome, intervalo de pontuação (só nas faixas) e
/// total de itens.
class PriorityGroupHeader extends StatelessWidget {
  const PriorityGroupHeader({
    super.key,
    required this.group,
    required this.count,
  });

  final DebtGroup group;
  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final items = count == 1 ? '1 item' : '$count itens';
    final priority = group.priority;

    return MergeSemantics(
      child: Semantics(
        header: true,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: ShapeDecoration(
                color: colors.groupColor(group),
                shape: const StadiumBorder(),
              ),
              child: Text(
                group.label,
                style: textTheme.labelMedium?.copyWith(
                  color: colors.groupOnColor(group),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                priority == null
                    ? items
                    : '${priority.minScore}–${priority.maxScore} · $items',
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
