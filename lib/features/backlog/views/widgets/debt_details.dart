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

  /// Largura de tela a partir da qual o card usa o layout de duas colunas.
  static const double wideMinWidth = 720;

  final DebtModel debt;
  final ValueChanged<Uri> onOpenLink;
  final VoidCallback onChangeStatus;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final description = debt.description;

    if (MediaQuery.sizeOf(context).width >= wideMinWidth) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Divider(height: 1, thickness: 1, color: colors.border),
          Padding(
            // Alinha com o título, depois do quadrado do score.
            padding: const EdgeInsets.fromLTRB(68, 16, 16, 18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _WideInfo(debt: debt, details: this),
                ),
                const SizedBox(width: 24),
                SizedBox(width: 280, child: _Classification(debt: debt)),
              ],
            ),
          ),
        ],
      );
    }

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

/// Coluna da esquerda no layout largo: descrição, dados, links e ações.
class _WideInfo extends StatelessWidget {
  const _WideInfo({required this.debt, required this.details});

  final DebtModel debt;
  final DebtDetails details;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final description = debt.description;
    final assignee = debt.assignee;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (description != null) ...[
          const _SectionLabel('Descrição'),
          Text(
            description,
            style: textTheme.bodyMedium?.copyWith(
              color: colors.textPrimary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
        ],
        _InfoRow(
          start: _Info(label: 'Sistema', value: debt.system),
          end: _Info(
            label: 'Componente',
            value: debt.component ?? 'Não informado',
          ),
        ),
        const SizedBox(height: 10),
        _InfoRow(
          start: _Info(
            label: 'Responsável',
            value: assignee == null
                ? 'Sem responsável'
                : [
                    assignee.name,
                    if (assignee.role.isNotEmpty) assignee.role,
                  ].join(' · '),
          ),
          end: _Info(label: 'Origem', value: debt.foundIn ?? 'Não informada'),
        ),
        if (debt.references.isNotEmpty) ...[
          const SizedBox(height: 14),
          DebtReferences(
            references: debt.references,
            onOpenLink: details.onOpenLink,
          ),
        ],
        const SizedBox(height: 16),
        Row(
          spacing: 8,
          children: [
            FilledButton(
              onPressed: details.onEdit,
              style: FilledButton.styleFrom(
                minimumSize: const Size(96, 42),
                padding: const EdgeInsets.symmetric(horizontal: 18),
              ),
              child: const Text('Editar'),
            ),
            OutlinedButton(
              onPressed: details.onChangeStatus,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 42),
                padding: const EdgeInsets.symmetric(horizontal: 18),
              ),
              child: const Text('Mudar status'),
            ),
          ],
        ),
      ],
    );
  }
}

/// Quadro "Classificação": as três notas em barras e a pontuação.
class _Classification extends StatelessWidget {
  const _Classification({required this.debt});

  final DebtModel debt;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final ratings = [
      ('Impacto', debt.impact),
      ('Risco', debt.risk),
      ('Esforço', debt.effort),
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _SectionLabel('Classificação'),
          for (final (label, value) in ratings) ...[
            MergeSemantics(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  Text(
                    '$value/5',
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 5),
            ExcludeSemantics(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: value / 5,
                  minHeight: 6,
                  color: colors.secondary,
                  backgroundColor: colors.border,
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          Divider(height: 12, thickness: 1, color: colors.border),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Pontuação',
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: colors.priorityColor(debt.score),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${debt.score} · ${debt.priority.label}',
                  style: textTheme.labelMedium?.copyWith(
                    color: colors.onPriorityColor(debt.score),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '(Impacto + Risco) × 2 + (6 − Esforço), de 1 a 100',
            style: textTheme.labelSmall?.copyWith(color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        header: true,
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
