import 'package:cleanstack/features/backlog/models/debt_model.dart';
import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Rodapé fixo com a prioridade calculada e o botão Salvar.
class ScoreFooter extends StatelessWidget {
  const ScoreFooter({
    super.key,
    required this.score,
    required this.isSaving,
    required this.onSave,
    this.maxContentWidth = double.infinity,
  });

  final int score;
  final bool isSaving;

  /// Nulo quando não há o que salvar.
  final VoidCallback? onSave;
  final double maxContentWidth;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final priority = DebtPriority.fromScore(score);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Material(
      color: colors.surface,
      shape: Border(top: BorderSide(color: colors.border)),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxContentWidth),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      liveRegion: true,
                      label:
                          'Prioridade calculada: ${priority.label}, '
                          'score $score',
                      excludeSemantics: true,
                      child: Row(
                        children: [
                          AnimatedContainer(
                            duration: reduceMotion
                                ? Duration.zero
                                : const Duration(milliseconds: 200),
                            width: 56,
                            height: 56,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: colors.priorityColor(score),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.all(6),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                '$score',
                                style: textTheme.titleLarge?.copyWith(
                                  color: colors.onPriorityColor(score),
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  priority.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.titleMedium?.copyWith(
                                    color: colors.textPrimary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  'Prioridade calculada',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colors.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(120, 52),
                      textStyle: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: isSaving ? null : onSave,
                    child: isSaving
                        ? SizedBox.square(
                            dimension: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: colors.textSecondary,
                              semanticsLabel: 'Salvando',
                            ),
                          )
                        : const Text('Salvar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
