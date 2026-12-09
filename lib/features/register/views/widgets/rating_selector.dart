import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:cleanstack/shared/widgets/form_label.dart';
import 'package:flutter/material.dart';

/// Nota de 1 a 5 em cinco botões. [isFromAi] mostra o selo "IA" no rótulo.
class RatingSelector extends StatelessWidget {
  const RatingSelector({
    super.key,
    required this.label,
    required this.scale,
    required this.value,
    required this.isFromAi,
    required this.onChanged,
  });

  final String label;

  /// O que os extremos significam, como "1 pouco · 5 muito".
  final String scale;
  final int value;
  final bool isFromAi;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FormLabel(
          label,
          badge: isFromAi ? const _AiBadge() : null,
          trailing: scale,
        ),
        Row(
          spacing: 8,
          children: [
            for (var option = 1; option <= 5; option++)
              Expanded(
                child: _Option(
                  value: option,
                  semanticLabel: '$label $option',
                  isSelected: option == value,
                  onTap: () => onChanged(option),
                  colors: colors,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _AiBadge extends StatelessWidget {
  const _AiBadge();

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Semantics(
      label: 'sugerido pela IA',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: colors.primary,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          'IA',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: colors.onPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.value,
    required this.semanticLabel,
    required this.isSelected,
    required this.onTap,
    required this.colors,
  });

  final int value;
  final String semanticLabel;
  final bool isSelected;
  final VoidCallback onTap;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      selected: isSelected,
      label: semanticLabel,
      excludeSemantics: true,
      child: Material(
        color: isSelected ? colors.primary : colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: isSelected ? colors.primary : colors.textPrimary,
            width: 1.2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 48,
            child: Center(
              child: Text(
                '$value',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: isSelected ? colors.onPrimary : colors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
