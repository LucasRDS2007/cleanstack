import 'package:cleanstack/features/backlog/models/debt_model.dart';
import 'package:cleanstack/features/dashboard/models/dashboard_model.dart';
import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Barra horizontal dividida pelas faixas de prioridade, da Crítica para a
/// Mínima. Cada faixa ocupa o espaço proporcional à contagem.
class PriorityBar extends StatelessWidget {
  const PriorityBar({
    super.key,
    required this.counts,
    this.fraction = 1,
    this.height = 12,
    this.showCounts = false,
    this.showTrack = false,
  });

  final PriorityCounts counts;

  /// Parte da largura que a barra ocupa, de 0 a 1. Serve para comparar
  /// barras entre si.
  final double fraction;
  final double height;

  /// Mostra o número dentro de cada faixa.
  final bool showCounts;

  /// Mostra um trilho cinza na largura toda.
  final bool showTrack;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final segments = [
      for (final priority in DebtPriority.values)
        if ((counts[priority] ?? 0) > 0) (priority, counts[priority]!),
    ];
    final radius = BorderRadius.circular(height >= 24 ? 6 : 4);

    return Semantics(
      label: segments.isEmpty
          ? 'Nenhuma'
          : segments.map((s) => '${s.$1.label} ${s.$2}').join(', '),
      excludeSemantics: true,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: showTrack ? colors.border : null,
          borderRadius: radius,
        ),
        alignment: Alignment.centerLeft,
        child: segments.isEmpty
            ? null
            : FractionallySizedBox(
                widthFactor: fraction.clamp(0, 1).toDouble(),
                child: ClipRRect(
                  borderRadius: radius,
                  child: Row(
                    spacing: 2,
                    children: [
                      for (final (priority, count) in segments)
                        Expanded(
                          flex: count,
                          child: ColoredBox(
                            color: colors.priorityColor(priority.minScore),
                            child: showCounts
                                ? Center(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        '$count',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelLarge
                                            ?.copyWith(
                                              color: colors.onPriorityColor(
                                                priority.minScore,
                                              ),
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                    ),
                                  )
                                : const SizedBox.expand(),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

/// Legenda das cores de prioridade.
class PriorityLegend extends StatelessWidget {
  const PriorityLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return ExcludeSemantics(
      child: Wrap(
        spacing: 14,
        runSpacing: 6,
        children: [
          for (final priority in DebtPriority.values)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: colors.priorityColor(priority.minScore),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  priority.label,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: colors.textSecondary),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
