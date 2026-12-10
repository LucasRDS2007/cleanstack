import 'package:cleanstack/features/backlog/controllers/backlog_controller.dart';
import 'package:cleanstack/features/backlog/models/debt_model.dart';
import 'package:cleanstack/features/backlog/views/widgets/debt_colors.dart';
import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Filtros fixos ao lado da lista, no layout largo. Fazem o mesmo que a
/// busca, os chips e o dialog do celular, mas aplicam na hora.
class FilterSidebar extends StatelessWidget {
  const FilterSidebar({super.key, required this.controller});

  final BacklogController controller;

  /// Selects da barra, na ordem do mockup.
  static const List<DebtFilterField> _selects = [
    DebtFilterField.system,
    DebtFilterField.type,
    DebtFilterField.status,
    DebtFilterField.assignee,
  ];

  /// Faixas primeiro e Concluídas no fim, que é como se lê a lista.
  static final List<DebtGroup> _groups = [
    ...DebtGroup.values.where((group) => group != DebtGroup.done),
    DebtGroup.done,
  ];

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    'Filtros',
                    style: textTheme.titleMedium?.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              TextButton(
                onPressed: controller.hasActiveFilters
                    ? controller.clearFilters
                    : null,
                style: TextButton.styleFrom(
                  foregroundColor: colors.textSecondary,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 36),
                  textStyle: textTheme.bodyMedium?.copyWith(
                    decoration: TextDecoration.underline,
                  ),
                ),
                child: const Text('Limpar'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const _Label('Buscar'),
          TextField(
            controller: controller.searchController,
            onChanged: controller.search,
            style: textTheme.bodyMedium?.copyWith(color: colors.textPrimary),
            cursorColor: colors.secondary,
            decoration: InputDecoration(
              isDense: true,
              hintText: 'Título ou descrição',
              prefixIcon: Icon(
                Icons.search_rounded,
                size: 20,
                color: colors.textSecondary,
              ),
              suffixIcon: controller.hasQuery
                  ? IconButton(
                      tooltip: 'Limpar busca',
                      onPressed: controller.clearSearch,
                      icon: Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: colors.textSecondary,
                      ),
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
          const SizedBox(height: 18),
          const _Label('Prioridade'),
          for (final group in _groups) ...[
            _GroupTile(
              group: group,
              count: controller.countOf(group),
              isSelected: controller.isSelected(group),
              onTap: () => controller.toggleGroup(group),
            ),
            const SizedBox(height: 8),
          ],
          for (final field in _selects) ...[
            const SizedBox(height: 10),
            _Label(field.label),
            _Select(
              label: field.label,
              value: controller.selectedOf(field),
              options: controller.optionsOf(field),
              onChanged: (value) => controller.selectFilter(field, value),
            ),
          ],
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ExcludeSemantics(
        child: Text(
          text.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppColors.of(context).textSecondary,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
          ),
        ),
      ),
    );
  }
}

class _GroupTile extends StatelessWidget {
  const _GroupTile({
    required this.group,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  final DebtGroup group;
  final int? count;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final count = this.count;

    return Semantics(
      button: true,
      selected: isSelected,
      label: [group.label, if (count != null) '$count itens'].join(', '),
      excludeSemantics: true,
      child: Material(
        color: isSelected
            ? colors.primary.withValues(alpha: 0.12)
            : colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: isSelected ? colors.secondary : colors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: colors.groupColor(group),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    group.label,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.textPrimary,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ),
                if (count != null)
                  Text(
                    '$count',
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Select extends StatelessWidget {
  const _Select({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final String? value;
  final List<String> options;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final style = Theme.of(
      context,
    ).textTheme.bodyMedium?.copyWith(color: colors.textPrimary);

    Widget option(String text, {bool muted = false}) => Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: muted ? style?.copyWith(color: colors.textSecondary) : style,
    );

    return Semantics(
      label: label,
      // initialValue só vale na criação; a chave recria o campo quando o
      // filtro muda por fora (Limpar, chips, dialog).
      child: DropdownButtonFormField<String>(
        key: ValueKey(value),
        initialValue: options.contains(value) ? value : null,
        isExpanded: true,
        isDense: true,
        style: style,
        dropdownColor: colors.surface,
        borderRadius: BorderRadius.circular(12),
        icon: Icon(
          Icons.keyboard_arrow_down_rounded,
          color: colors.textPrimary,
        ),
        decoration: const InputDecoration(
          contentPadding: EdgeInsets.fromLTRB(12, 12, 8, 12),
        ),
        items: [
          DropdownMenuItem<String>(child: option('Todos', muted: true)),
          for (final item in options)
            DropdownMenuItem<String>(value: item, child: option(item)),
        ],
        onChanged: onChanged,
      ),
    );
  }
}
