import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:flutter/material.dart';

enum AppSection { backlog, dashboard }

/// Barra inferior do app. Ações sem callback aparecem, mas não respondem.
class AppBottomBar extends StatelessWidget {
  const AppBottomBar({
    super.key,
    required this.current,
    this.onBacklogTap,
    this.onAddTap,
    this.onDashboardTap,
  });

  final AppSection current;
  final VoidCallback? onBacklogTap;
  final VoidCallback? onAddTap;
  final VoidCallback? onDashboardTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Material(
      color: colors.surface,
      shape: Border(top: BorderSide(color: colors.border)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Expanded(
                child: _Item(
                  icon: Icons.format_list_bulleted_rounded,
                  label: 'Lista',
                  isActive: current == AppSection.backlog,
                  onTap: onBacklogTap,
                ),
              ),
              _AddButton(onTap: onAddTap),
              Expanded(
                child: _Item(
                  icon: Icons.bar_chart_rounded,
                  label: 'Painel',
                  isActive: current == AppSection.dashboard,
                  onTap: onDashboardTap,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.icon,
    required this.label,
    required this.isActive,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final color = isActive ? colors.secondary : colors.textSecondary;

    return Semantics(
      button: true,
      selected: isActive,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22, color: color),
              const SizedBox(height: 4),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: color,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Semantics(
      button: true,
      label: 'Nova dívida',
      child: Material(
        color: colors.primary,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox.square(
            dimension: 52,
            child: Icon(Icons.add_rounded, size: 28, color: colors.onPrimary),
          ),
        ),
      ),
    );
  }
}
