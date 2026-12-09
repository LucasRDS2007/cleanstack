import 'package:cleanstack/features/backlog/models/debt_model.dart';
import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:cleanstack/shared/utils.dart';
import 'package:flutter/material.dart';

/// Responsável pela dívida: iniciais, nome e cargo.
class DebtOwner extends StatelessWidget {
  const DebtOwner({super.key, required this.assignee});

  final DebtAssignee? assignee;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final name = assignee?.name;
    final role = assignee?.role;

    return MergeSemantics(
      child: Row(
        children: [
          ExcludeSemantics(
            child: CircleAvatar(
              radius: 20,
              backgroundColor: name == null
                  ? colors.background
                  : colors.primary.withValues(alpha: 0.16),
              foregroundColor: name == null
                  ? colors.textSecondary
                  : colors.secondary,
              child: name == null
                  ? const Icon(Icons.person_outline_rounded, size: 20)
                  : Text(
                      Utils.iniciais(name),
                      textScaler: TextScaler.noScaling,
                      style: textTheme.labelLarge?.copyWith(
                        color: colors.secondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name ?? 'Sem responsável',
                  semanticsLabel: name == null ? null : 'Responsável: $name',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (role != null)
                  Text(
                    role,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
