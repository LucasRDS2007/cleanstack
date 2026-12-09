import 'package:cleanstack/features/backlog/models/debt_model.dart';
import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:flutter/painting.dart';

/// Cores da lista de dívidas: concluídas em cinza, as demais pela faixa.
extension DebtColors on AppColors {
  Color groupColor(DebtGroup group) {
    final priority = group.priority;
    return priority == null ? done : priorityColor(priority.minScore);
  }

  Color debtColor(DebtModel debt) =>
      debt.status == DebtStatus.done ? done : priorityColor(debt.score);

  Color onDebtColor(DebtModel debt) =>
      debt.status == DebtStatus.done ? onDone : onPriorityColor(debt.score);
}

/// Texto sobre a cor do grupo: o escuro de cada token.
extension DebtGroupOnColor on AppColors {
  Color groupOnColor(DebtGroup group) {
    final priority = group.priority;
    return priority == null ? onDone : onPriorityColor(priority.minScore);
  }
}
