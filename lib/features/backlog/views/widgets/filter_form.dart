import 'package:cleanstack/features/backlog/controllers/backlog_controller.dart';
import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:cleanstack/shared/widgets/app_chip.dart';
import 'package:flutter/material.dart';

/// Filtros da lista, com busca de opções e seleção múltipla em cada grupo.
class FilterForm extends StatelessWidget {
  const FilterForm({super.key, required this.controller});

  final BacklogController controller;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    // O dialog fica fora do provider da rota, por isso escuta direto.
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final groups = controller.filterOptions;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
            TextField(
              onChanged: controller.searchFilterOptions,
              style: textTheme.bodyMedium?.copyWith(color: colors.textPrimary),
              cursorColor: colors.secondary,
              decoration: InputDecoration(
                hintText: 'Nome, cargo, sistema...',
                hintStyle: textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: colors.textSecondary,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: colors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: colors.secondary, width: 1.5),
                ),
              ),
            ),
            if (groups.isEmpty)
              Text(
                'Nenhuma opção encontrada.',
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            for (final MapEntry(key: field, value: options) in groups.entries)
              _FilterGroup(
                title: field.label,
                options: options,
                isSelected: (value) => controller.isInDraft(field, value),
                onToggle: (value) => controller.toggleDraft(field, value),
              ),
            TextButton.icon(
              onPressed: controller.hasDraft ? controller.clearDraft : null,
              style: TextButton.styleFrom(
                foregroundColor: colors.secondary,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              icon: const Icon(Icons.close_rounded, size: 18),
              label: const Text('Limpar seleção'),
            ),
          ],
        );
      },
    );
  }
}

class _FilterGroup extends StatelessWidget {
  const _FilterGroup({
    required this.title,
    required this.options,
    required this.isSelected,
    required this.onToggle,
  });

  final String title;
  final List<String> options;
  final bool Function(String value) isSelected;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.of(context).textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in options)
              AppChip(
                label: option,
                isSelected: isSelected(option),
                onTap: () => onToggle(option),
              ),
          ],
        ),
      ],
    );
  }
}
