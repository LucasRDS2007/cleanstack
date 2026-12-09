import 'package:cleanstack/features/backlog/models/debt_model.dart';
import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:cleanstack/features/backlog/views/widgets/debt_colors.dart';
import 'package:cleanstack/shared/widgets/app_chip.dart';
import 'package:flutter/material.dart';

/// Linha rolável de grupos (Concluídas e faixas), com seleção múltipla.
class PriorityChips extends StatelessWidget {
  const PriorityChips({
    super.key,
    required this.padding,
    required this.countOf,
    required this.isSelected,
    required this.onToggle,
  });

  final EdgeInsets padding;

  /// Total de cada grupo, ou `null` enquanto ainda não há dados.
  final int? Function(DebtGroup group) countOf;
  final bool Function(DebtGroup group) isSelected;
  final ValueChanged<DebtGroup> onToggle;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        spacing: 8,
        children: [
          for (final group in DebtGroup.values)
            AppChip(
              label: [group.label, ?countOf(group)].join(' '),
              dotColor: AppColors.of(context).groupColor(group),
              isSelected: isSelected(group),
              onTap: () => onToggle(group),
            ),
        ],
      ),
    );
  }
}
