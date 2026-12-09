import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Indicador do topo do Painel: rótulo, número grande e legenda.
/// [accent] desenha uma faixa colorida no topo; [highlighted] inverte as
/// cores, para o indicador principal.
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.caption,
    this.accent,
    this.highlighted = false,
  });

  final String label;
  final int value;
  final String caption;
  final Color? accent;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final background = highlighted ? colors.textPrimary : colors.surface;
    final foreground = highlighted ? colors.surface : colors.textPrimary;
    final muted = highlighted
        ? colors.surface.withValues(alpha: 0.75)
        : colors.textSecondary;
    final accent = this.accent;

    return Semantics(
      label: '$label: $value, $caption',
      excludeSemantics: true,
      child: Container(
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: highlighted ? colors.textPrimary : colors.border,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(height: 4, color: accent ?? Colors.transparent),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: textTheme.bodyMedium?.copyWith(color: foreground),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$value',
                    style: textTheme.headlineMedium?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    caption,
                    style: textTheme.bodySmall?.copyWith(color: muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
