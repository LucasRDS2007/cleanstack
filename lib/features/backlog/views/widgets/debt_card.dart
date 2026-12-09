import 'package:cleanstack/features/backlog/models/debt_model.dart';
import 'package:cleanstack/features/backlog/views/widgets/debt_colors.dart';
import 'package:cleanstack/features/backlog/views/widgets/debt_details.dart';
import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Card da dívida. Fechado mostra o resumo; ao toque, expande no próprio lugar
/// com as especificações.
class DebtCard extends StatelessWidget {
  const DebtCard({
    super.key,
    required this.debt,
    required this.isExpanded,
    required this.onToggle,
    required this.onOpenLink,
    required this.onChangeStatus,
    required this.onEdit,
  });

  final DebtModel debt;
  final bool isExpanded;
  final VoidCallback onToggle;
  final ValueChanged<Uri> onOpenLink;
  final VoidCallback onChangeStatus;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 260);

    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colors.border),
      ),
      // Deixa a faixa de prioridade por cima da borda.
      borderOnForeground: false,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: colors.debtColor(debt),
            child: const SizedBox(height: 4),
          ),
          Semantics(
            button: true,
            expanded: isExpanded,
            child: InkWell(
              onTap: onToggle,
              child: _Summary(
                debt: debt,
                isExpanded: isExpanded,
                duration: duration,
              ),
            ),
          ),
          TweenAnimationBuilder<double>(
            tween: Tween(end: isExpanded ? 1 : 0),
            duration: duration,
            curve: Curves.easeInOutCubic,
            builder: (_, value, child) {
              if (value == 0) return const SizedBox.shrink();
              return ClipRect(
                child: Align(
                  alignment: Alignment.topCenter,
                  heightFactor: value,
                  child: Opacity(opacity: value, child: child),
                ),
              );
            },
            child: DebtDetails(
              debt: debt,
              onOpenLink: onOpenLink,
              onChangeStatus: onChangeStatus,
              onEdit: onEdit,
            ),
          ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.debt,
    required this.isExpanded,
    required this.duration,
  });

  final DebtModel debt;
  final bool isExpanded;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            padding: const EdgeInsets.all(6),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.debtColor(debt),
              borderRadius: BorderRadius.circular(10),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${debt.score}',
                semanticsLabel: 'Pontuação ${debt.score}',
                style: textTheme.titleMedium?.copyWith(
                  color: colors.onDebtColor(debt),
                  // 18px em negrito conta como texto grande para o contraste.
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0,
                ),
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
                  style: textTheme.titleSmall?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  ['${debt.system} · ${debt.type}', ?debt.component].join('\n'),
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          AnimatedRotation(
            turns: isExpanded ? 0.5 : 0,
            duration: duration,
            curve: Curves.easeInOutCubic,
            child: Icon(
              Icons.keyboard_arrow_down_rounded,
              color: colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
