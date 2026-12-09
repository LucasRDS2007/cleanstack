import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Rótulo em cima de um campo, com um complemento opcional à direita
/// (contagem, escala). Sem espaço, o complemento desce para a linha de baixo.
class FormLabel extends StatelessWidget {
  const FormLabel(this.text, {super.key, this.badge, this.trailing});

  final String text;

  /// Marcador logo depois do texto.
  final Widget? badge;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final badge = this.badge;
    final trailing = this.trailing;

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 2,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  text,
                  style: textTheme.titleSmall?.copyWith(
                    color: colors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (badge != null) ...[const SizedBox(width: 6), badge],
            ],
          ),
          if (trailing != null)
            Text(
              trailing,
              style: textTheme.bodySmall?.copyWith(
                color: colors.textSecondary,
                fontSize: 13,
              ),
            ),
        ],
      ),
    );
  }
}
