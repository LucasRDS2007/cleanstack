import 'dart:ui';

import 'package:cleanstack/features/register/controllers/register_controller.dart';
import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:cleanstack/shared/widgets/form_label.dart';
import 'package:flutter/material.dart';

/// Lista editável de links e referências. Aceita qualquer texto: o que for
/// http(s) vira link no card.
class ReferencesField extends StatelessWidget {
  const ReferencesField({
    super.key,
    required this.inputs,
    required this.count,
    required this.onAdd,
    required this.onRemove,
  });

  final List<ReferenceInput> inputs;

  /// Linhas preenchidas.
  final int count;
  final VoidCallback onAdd;
  final ValueChanged<Key> onRemove;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FormLabel(
          'Links e referências',
          trailing: switch (count) {
            0 => null,
            1 => '1 link',
            _ => '$count links',
          },
        ),
        for (final (index, input) in inputs.indexed)
          Padding(
            key: input.key,
            padding: const EdgeInsets.only(bottom: 8),
            child: _ReferenceRow(
              input: input,
              position: index + 1,
              onRemove: () => onRemove(input.key),
            ),
          ),
        _AddButton(onTap: onAdd),
      ],
    );
  }
}

class _ReferenceRow extends StatelessWidget {
  const _ReferenceRow({
    required this.input,
    required this.position,
    required this.onRemove,
  });

  final ReferenceInput input;
  final int position;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Row(
      children: [
        ExcludeSemantics(
          child: Icon(
            Icons.link_rounded,
            size: 22,
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Semantics(
            label: 'Link $position',
            child: TextField(
              controller: input.text,
              autofocus: input.autofocus,
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.done,
              autocorrect: false,
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: colors.textPrimary),
              cursorColor: colors.secondary,
              decoration: const InputDecoration(
                hintText: 'Cole um link ou caminho',
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Material(
          color: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: colors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onRemove,
            child: Tooltip(
              message: 'Remover link $position',
              child: SizedBox.square(
                dimension: 52,
                child: Icon(Icons.close_rounded, color: colors.textPrimary),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final radius = BorderRadius.circular(12);

    return Semantics(
      button: true,
      child: CustomPaint(
        painter: _DashedBorderPainter(
          color: colors.textSecondary,
          radius: const Radius.circular(12),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add_rounded, color: colors.textPrimary),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Adicionar link',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: colors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color, required this.radius});

  static const double _dash = 6;
  static const double _gap = 4;

  final Color color;
  final Radius radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final outline = Path()
      ..addRRect(RRect.fromRectAndRadius(Offset.zero & size, radius));

    for (final PathMetric metric in outline.computeMetrics()) {
      for (var start = 0.0; start < metric.length; start += _dash + _gap) {
        canvas.drawPath(metric.extractPath(start, start + _dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
