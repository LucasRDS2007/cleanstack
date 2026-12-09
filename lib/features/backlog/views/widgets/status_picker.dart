import 'package:cleanstack/features/backlog/models/debt_model.dart';
import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Lista de status com seleção única. Guarda só o rascunho da escolha; quem
/// aplica a mudança é quem usa o widget.
class StatusPicker extends StatefulWidget {
  const StatusPicker({
    super.key,
    required this.initial,
    required this.onChanged,
  });

  final DebtStatus initial;
  final ValueChanged<DebtStatus> onChanged;

  @override
  State<StatusPicker> createState() => _StatusPickerState();
}

class _StatusPickerState extends State<StatusPicker> {
  late DebtStatus _selected = widget.initial;

  void _select(DebtStatus status) {
    setState(() => _selected = status);
    widget.onChanged(status);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 8,
      children: [
        for (final status in DebtStatus.values)
          _StatusOption(
            status: status,
            isSelected: status == _selected,
            onTap: () => _select(status),
          ),
      ],
    );
  }
}

class _StatusOption extends StatelessWidget {
  const _StatusOption({
    required this.status,
    required this.isSelected,
    required this.onTap,
  });

  final DebtStatus status;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: isSelected,
      child: Material(
        color: isSelected
            ? colors.primary.withValues(alpha: 0.12)
            : colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: isSelected ? colors.secondary : colors.border,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              spacing: 10,
              children: [
                Icon(
                  isSelected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 20,
                  color: isSelected ? colors.secondary : colors.textSecondary,
                ),
                Expanded(
                  child: Text(
                    status.label,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.textPrimary,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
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
