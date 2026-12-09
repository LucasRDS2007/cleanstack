import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Esqueleto da lista, em tons neutros para não sugerir uma prioridade.
class BacklogSkeleton extends StatelessWidget {
  const BacklogSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Semantics(
      label: 'Carregando dívidas',
      excludeSemantics: true,
      child: Skeletonizer.zone(
        effect: ShimmerEffect(
          baseColor: colors.border,
          highlightColor: colors.surfaceVariant,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Bone(
              width: 140,
              height: 20,
              borderRadius: BorderRadius.circular(10),
            ),
            for (var i = 0; i < 5; i++) const _CardSkeleton(),
          ],
        ),
      ),
    );
  }
}

class _CardSkeleton extends StatelessWidget {
  const _CardSkeleton();

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Bone.square(size: 44, borderRadius: BorderRadius.circular(10)),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                FractionallySizedBox(
                  widthFactor: 0.9,
                  child: _Line(height: 12),
                ),
                FractionallySizedBox(
                  widthFactor: 0.5,
                  child: _Line(height: 12),
                ),
                FractionallySizedBox(
                  widthFactor: 0.7,
                  child: _Line(height: 10),
                ),
              ],
            ),
          ),
          const SizedBox(width: 32),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) => Bone(
    width: double.infinity,
    height: height,
    borderRadius: BorderRadius.circular(height / 2),
  );
}
