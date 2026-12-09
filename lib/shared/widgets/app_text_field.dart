import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:cleanstack/shared/widgets/form_label.dart';
import 'package:flutter/material.dart';

/// Campo de texto com rótulo em cima. O visual vem do `inputDecorationTheme`.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.errorText,
    this.focusNode,
    this.minLines,
    this.maxLines = 1,
    this.keyboardType,
    this.textInputAction,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? errorText;
  final FocusNode? focusNode;
  final int? minLines;
  final int? maxLines;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // O leitor de tela lê o rótulo no próprio campo.
        ExcludeSemantics(child: FormLabel(label)),
        Semantics(
          label: label,
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            minLines: minLines,
            maxLines: maxLines,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            textCapitalization: TextCapitalization.sentences,
            onTapOutside: (_) => FocusScope.of(context).unfocus(),
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: colors.textPrimary),
            cursorColor: colors.secondary,
            decoration: InputDecoration(hintText: hint, errorText: errorText),
          ),
        ),
      ],
    );
  }
}
