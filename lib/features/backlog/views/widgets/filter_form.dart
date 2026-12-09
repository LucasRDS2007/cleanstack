import 'package:cleanstack/features/backlog/models/debt_model.dart';
import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:cleanstack/shared/widgets/app_chip.dart';
import 'package:flutter/material.dart';

/// Filtros por status, sistema e responsável, com uma opção por grupo, como no
/// contrato. Guarda só o rascunho; quem aplica é quem usa o widget.
class FilterForm extends StatefulWidget {
  const FilterForm({
    super.key,
    required this.initial,
    required this.systems,
    required this.assignees,
    required this.onChanged,
  });

  final DebtFilter initial;
  final List<String> systems;
  final List<String> assignees;
  final ValueChanged<DebtFilter> onChanged;

  @override
  State<FilterForm> createState() => _FilterFormState();
}

class _FilterFormState extends State<FilterForm> {
  late DebtFilter _filter = widget.initial;

  void _update(DebtFilter filter) {
    setState(() => _filter = filter);
    widget.onChanged(filter);
  }

  @override
  Widget build(BuildContext context) {
    final (:status, :system, :assignee) = _filter;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        _FilterGroup<DebtStatus>(
          title: 'Status',
          options: DebtStatus.values,
          selected: status,
          labelOf: (value) => value.label,
          onChanged: (value) =>
              _update((status: value, system: system, assignee: assignee)),
        ),
        _FilterGroup<String>(
          title: 'Sistema',
          options: widget.systems,
          selected: system,
          labelOf: (value) => value,
          onChanged: (value) =>
              _update((status: status, system: value, assignee: assignee)),
        ),
        _FilterGroup<String>(
          title: 'Responsável',
          options: widget.assignees,
          selected: assignee,
          labelOf: (value) => value,
          onChanged: (value) =>
              _update((status: status, system: system, assignee: value)),
        ),
        TextButton.icon(
          onPressed: _filter == emptyDebtFilter
              ? null
              : () => _update(emptyDebtFilter),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.of(context).secondary,
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
          icon: const Icon(Icons.close_rounded, size: 18),
          label: const Text('Limpar seleção'),
        ),
      ],
    );
  }
}

class _FilterGroup<T> extends StatelessWidget {
  const _FilterGroup({
    required this.title,
    required this.options,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
  });

  final String title;
  final List<T> options;
  final T? selected;
  final String Function(T value) labelOf;

  /// Recebe `null` quando a opção marcada é tocada de novo.
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    if (options.isEmpty) return const SizedBox.shrink();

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
                label: labelOf(option),
                isSelected: option == selected,
                onTap: () => onChanged(option == selected ? null : option),
              ),
          ],
        ),
      ],
    );
  }
}
