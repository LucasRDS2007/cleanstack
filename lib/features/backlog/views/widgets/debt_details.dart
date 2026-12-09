import 'package:cleanstack/features/backlog/models/debt_model.dart';
import 'package:cleanstack/features/backlog/views/widgets/debt_owner.dart';
import 'package:cleanstack/features/backlog/views/widgets/debt_references.dart';
import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Especificações exibidas quando o card está expandido.
class DebtDetails extends StatelessWidget {
  const DebtDetails({
    super.key,
    required this.debt,
    required this.onOpenLink,
    required this.onChangeStatus,
    required this.onEdit,
  });

  final DebtModel debt;
  final ValueChanged<Uri> onOpenLink;
  final VoidCallback onChangeStatus;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final description = debt.description;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Divider(height: 1, thickness: 1, color: colors.border),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (description != null) ...[
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.textPrimary,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: _Metric(label: 'Impacto', value: debt.impact),
                  ),
                  Expanded(
                    child: _Metric(label: 'Risco', value: debt.risk),
                  ),
                  Expanded(
                    child: _Metric(label: 'Esforço', value: debt.effort),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              DebtOwner(assignee: debt.assignee),
              const SizedBox(height: 14),
              _InfoRow(
                start: _Info(label: 'Status', value: debt.status.label),
                end: _Info(
                  label: 'Origem',
                  value: debt.foundIn ?? 'Não informada',
                ),
              ),
              if (debt.references.isNotEmpty) ...[
                const SizedBox(height: 12),
                DebtReferences(
                  references: debt.references,
                  onOpenLink: onOpenLink,
                ),
              ],
              const SizedBox(height: 14),
              _Actions(onChangeStatus: onChangeStatus, onEdit: onEdit),
            ],
          ),
        ),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: textTheme.bodySmall?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
            Text(
              '$value',
              style: textTheme.titleMedium?.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.start, required this.end});

  final Widget start;
  final Widget end;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Expanded(child: start),
        Expanded(child: end),
      ],
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
          ),
          Text(
            value,
            style: textTheme.bodySmall?.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.onChangeStatus, required this.onEdit});

  final VoidCallback onChangeStatus;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8,
      children: [
        Expanded(
          child: FilledButton(
            onPressed: onEdit,
            child: const Text('Editar', textAlign: TextAlign.center),
          ),
        ),
        Expanded(
          child: OutlinedButton(
            onPressed: onChangeStatus,
            child: const Text('Mudar status', textAlign: TextAlign.center),
          ),
        ),
      ],
    );
  }
}
