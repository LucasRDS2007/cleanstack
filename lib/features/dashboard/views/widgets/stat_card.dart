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
    // O destaque usa as cores da barra superior: preto nos dois temas, como
    // no mockup.
    final background = highlighted ? colors.appBar : colors.surface;
    final foreground = highlighted ? colors.onAppBar : colors.textPrimary;
    final muted = highlighted
        ? colors.onAppBar.withValues(alpha: 0.75)
        : colors.textSecondary;
    final accent = this.accent;

    return Semantics(
      label: '$label: $value, $caption',
      excludeSemantics: true,
      // DecoratedBox, e não Container: o Container recua o filho pela
      // largura da borda, e essa linha de 1px aparecia acima da faixa.
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: highlighted ? colors.appBar : colors.border,
            ),
          ),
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
      ),
    );
  }
}
