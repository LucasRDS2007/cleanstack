import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:cleanstack/shared/widgets/form_label.dart';
import 'package:flutter/material.dart';

/// Select com rótulo em cima, no mesmo visual do [TextField].
///
/// Com [emptyLabel], a lista ganha uma opção vazia (`null`) com esse texto,
/// para campos opcionais.
class AppSelect<T> extends StatelessWidget {
  const AppSelect({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
    this.hint = 'Selecionar',
    this.emptyLabel,
    this.errorText,
  });

  final String label;
  final T? value;
  final List<T> items;
  final String Function(T item) itemLabel;
  final ValueChanged<T?> onChanged;
  final String hint;
  final String? emptyLabel;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final style = Theme.of(
      context,
    ).textTheme.bodyLarge?.copyWith(color: colors.textPrimary);
    final emptyLabel = this.emptyLabel;

    Widget option(String text, {bool muted = false}) => Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: muted ? style?.copyWith(color: colors.textSecondary) : style,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(child: FormLabel(label)),
        Semantics(
          label: label,
          child: DropdownButtonFormField<T>(
            initialValue: value,
            isExpanded: true,
            style: style,
            dropdownColor: colors.surface,
            borderRadius: BorderRadius.circular(12),
            icon: Icon(
              Icons.keyboard_arrow_down_rounded,
              color: colors.textPrimary,
            ),
            hint: option(hint, muted: true),
            decoration: InputDecoration(
              errorText: errorText,
              contentPadding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
            ),
            items: [
              if (emptyLabel != null)
                DropdownMenuItem<T>(child: option(emptyLabel, muted: true)),
              for (final item in items)
                DropdownMenuItem<T>(
                  value: item,
                  child: option(itemLabel(item)),
                ),
            ],
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
