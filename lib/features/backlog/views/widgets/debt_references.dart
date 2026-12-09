import 'package:cleanstack/features/backlog/models/debt_model.dart';
import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Links e referências da dívida. Links abrem ao toque; textos só são exibidos.
class DebtReferences extends StatelessWidget {
  const DebtReferences({
    super.key,
    required this.references,
    required this.onOpenLink,
  });

  final List<String> references;
  final ValueChanged<Uri> onOpenLink;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Links e referências',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: 6),
        Material(
          color: colors.background,
          borderRadius: BorderRadius.circular(10),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final (index, reference) in references.indexed) ...[
                if (index > 0)
                  Divider(height: 1, thickness: 1, color: colors.border),
                _ReferenceTile(reference: reference, onOpenLink: onOpenLink),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ReferenceTile extends StatelessWidget {
  const _ReferenceTile({required this.reference, required this.onOpenLink});

  final String reference;
  final ValueChanged<Uri> onOpenLink;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final link = DebtModel.linkFrom(reference);
    final isLink = link != null;

    return Semantics(
      link: isLink,
      child: InkWell(
        onTap: isLink ? () => onOpenLink(link) : null,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            spacing: 10,
            children: [
              Icon(
                isLink ? Icons.link_rounded : Icons.notes_rounded,
                size: 20,
                color: isLink ? colors.secondary : colors.textSecondary,
              ),
              Expanded(
                child: Text(
                  // O protocolo só ocupa espaço na leitura.
                  isLink
                      ? reference.trim().replaceFirst(
                          RegExp('^https?://(www[.])?', caseSensitive: false),
                          '',
                        )
                      : reference,
                  maxLines: isLink ? 1 : null,
                  overflow: isLink ? TextOverflow.ellipsis : null,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isLink ? colors.secondary : colors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (isLink)
                Icon(
                  Icons.open_in_new_rounded,
                  size: 16,
                  color: colors.textSecondary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
