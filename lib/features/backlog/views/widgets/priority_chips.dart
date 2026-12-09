import 'package:cleanstack/features/backlog/models/debt_model.dart';
import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:cleanstack/shared/widgets/app_chip.dart';
import 'package:flutter/material.dart';

/// Linha rolável de prioridades, com seleção múltipla.
class PriorityChips extends StatelessWidget {
  const PriorityChips({
    super.key,
    required this.padding,
    required this.countOf,
    required this.isSelected,
    required this.onToggle,
  });

  final EdgeInsets padding;

  /// Total de cada faixa, ou `null` enquanto ainda não há dados.
  final int? Function(DebtPriority priority) countOf;
  final bool Function(DebtPriority priority) isSelected;
  final ValueChanged<DebtPriority> onToggle;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        spacing: 8,
        children: [
          for (final priority in DebtPriority.values)
            AppChip(
              label: [priority.label, ?countOf(priority)].join(' '),
              dotColor: AppColors.of(context).priorityColor(priority.minScore),
              isSelected: isSelected(priority),
              onTap: () => onToggle(priority),
            ),
        ],
      ),
    );
  }
}
