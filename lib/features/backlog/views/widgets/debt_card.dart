import 'package:cleanstack/features/backlog/models/debt_model.dart';
import 'package:cleanstack/features/backlog/views/widgets/debt_colors.dart';
import 'package:cleanstack/features/backlog/views/widgets/debt_details.dart';
import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:cleanstack/shared/utils.dart';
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

/// Status em formato de pílula: contorno em "A fazer", preenchido em
/// "Em andamento" e na cor de concluída em "Concluída".
class DebtStatusPill extends StatelessWidget {
  const DebtStatusPill({super.key, required this.status});

  final DebtStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final (background, foreground) = switch (status) {
      DebtStatus.todo => (Colors.transparent, colors.textPrimary),
      DebtStatus.inProgress => (colors.textPrimary, colors.surface),
      DebtStatus.done => (colors.done, colors.onDone),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: status == DebtStatus.todo ? colors.textPrimary : background,
        ),
      ),
      child: Text(
        status.label,
        semanticsLabel: 'Status: ${status.label}',
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _Initials extends StatelessWidget {
  const _Initials({required this.name});

  final String? name;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final name = this.name;

    return Tooltip(
      message: name ?? 'Sem responsável',
      child: CircleAvatar(
        radius: 16,
        backgroundColor: colors.surfaceVariant,
        foregroundColor: colors.textPrimary,
        child: name == null
            ? const Icon(Icons.person_outline_rounded, size: 16)
            : Text(
                Utils.iniciais(name),
                textScaler: TextScaler.noScaling,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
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
    // Com espaço, status e responsável já aparecem com o card fechado.
    final isWide = MediaQuery.sizeOf(context).width >= DebtDetails.wideMinWidth;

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
                  // Largo, o componente fica só nos detalhes.
                  [
                    '${debt.system} · ${debt.type}',
                    if (!isWide) ?debt.component,
                  ].join('\n'),
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (isWide)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 10,
                children: [
                  DebtStatusPill(status: debt.status),
                  _Initials(name: debt.assignee?.name),
                ],
              ),
            )
          else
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
