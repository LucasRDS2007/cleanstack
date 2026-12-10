import 'package:cleanstack/features/backlog/models/debt_model.dart';
import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// "Prioridade calculada" do layout largo: score, faixa, o que fazer com ela
/// e a régua das cinco faixas com a posição atual.
class ScoreCard extends StatelessWidget {
  const ScoreCard({super.key, required this.score});

  final int score;

  static const Map<DebtPriority, String> _advice = {
    DebtPriority.critical: 'Tratar agora',
    DebtPriority.high: 'Entrar na próxima sprint',
    DebtPriority.medium: 'Incluir no planejamento do mês',
    DebtPriority.low: 'Resolver quando houver folga',
    DebtPriority.minimal: 'Registrar e acompanhar',
  };

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final priority = DebtPriority.fromScore(score);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 220);

    return Semantics(
      liveRegion: true,
      label:
          'Prioridade calculada: ${priority.label}, score $score. '
          '${_advice[priority]}.',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colors.primary, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Prioridade calculada',
              style: textTheme.titleMedium?.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                AnimatedContainer(
                  duration: duration,
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.priorityColor(score),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$score',
                    style: textTheme.headlineSmall?.copyWith(
                      color: colors.onPriorityColor(score),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        priority.label,
                        style: textTheme.titleLarge?.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        _advice[priority]!,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _Scale(score: score, duration: duration),
            const SizedBox(height: 12),
            Text(
              '(Impacto + Risco) × 2 + (6 − Esforço), normalizado de 1 a 100.',
              style: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

/// Régua das faixas, da mínima à crítica, com uma seta no score.
class _Scale extends StatelessWidget {
  const _Scale({required this.score, required this.duration});

  final int score;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final bands = DebtPriority.values.reversed.toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: 3,
          children: [
            for (final band in bands)
              Expanded(
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: colors.priorityColor(band.minScore),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        AnimatedAlign(
          duration: duration,
          curve: Curves.easeOutCubic,
          // -1 é o começo da régua e 1 o fim.
          alignment: Alignment(score / 50 - 1, 0),
          child: Icon(
            Icons.arrow_drop_up_rounded,
            size: 24,
            color: colors.textPrimary,
          ),
        ),
      ],
    );
  }
}
