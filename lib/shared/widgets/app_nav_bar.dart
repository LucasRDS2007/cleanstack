import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:cleanstack/shared/theme/theme_controller.dart';
import 'package:cleanstack/shared/widgets/app_bottom_bar.dart';
import 'package:cleanstack/shared/widgets/app_top_bar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Quando o app troca o layout de celular pelo de tela larga (web e
/// desktop): barra de navegação no topo, filtros fixos e colunas.
abstract final class AppLayout {
  static const double wideMinWidth = 1024;

  /// Largura máxima do conteúdo no layout largo.
  static const double wideMaxContentWidth = 1240;

  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= wideMinWidth;
}

/// Barra superior do layout largo: marca, abas, tema e "Nova dívida". Sem
/// [current], as abas somem (telas internas, como o formulário).
class AppNavBar extends StatelessWidget implements PreferredSizeWidget {
  const AppNavBar({
    super.key,
    this.current,
    this.onBacklogTap,
    this.onDashboardTap,
    this.isDashboardLoading = false,
    this.onAddTap,
  });

  static const double _height = 68;

  final AppSection? current;
  final VoidCallback? onBacklogTap;
  final VoidCallback? onDashboardTap;
  final bool isDashboardLoading;
  final VoidCallback? onAddTap;

  @override
  Size get preferredSize => const Size.fromHeight(_height);

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final current = this.current;
    final onAddTap = this.onAddTap;

    return Material(
      color: colors.appBar,
      // Linha da marca na base, como no mockup.
      shape: Border(bottom: BorderSide(color: colors.primary, width: 2)),
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppLayout.wideMaxContentWidth + 64,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Row(
                children: [
                  const AppBrand(),
                  if (current != null) ...[
                    const SizedBox(width: 24),
                    _Tab(
                      label: 'Lista',
                      isActive: current == AppSection.backlog,
                      onTap: onBacklogTap,
                    ),
                    const SizedBox(width: 6),
                    _Tab(
                      label: 'Painel',
                      isActive: current == AppSection.dashboard,
                      isLoading: isDashboardLoading,
                      onTap: isDashboardLoading ? null : onDashboardTap,
                    ),
                  ],
                  const Spacer(),
                  const _ThemeButton(),
                  if (onAddTap != null) ...[
                    const SizedBox(width: 10),
                    FilledButton.icon(
                      onPressed: onAddTap,
                      style: FilledButton.styleFrom(
                        backgroundColor: colors.primary,
                        foregroundColor: colors.onPrimary,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        minimumSize: const Size(0, 44),
                      ),
                      icon: const Icon(Icons.add_rounded, size: 20),
                      label: const Text('Nova dívida'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.isActive,
    this.isLoading = false,
    this.onTap,
  });

  final String label;
  final bool isActive;
  final bool isLoading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isEnabled = onTap != null;
    final foreground = isActive
        ? colors.onPrimary
        : colors.onAppBar.withValues(alpha: isEnabled ? 1 : 0.45);

    return Semantics(
      button: true,
      selected: isActive,
      enabled: isEnabled,
      label: isLoading ? '$label, carregando' : label,
      excludeSemantics: true,
      child: Material(
        color: isActive ? colors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: isActive ? null : onTap,
          mouseCursor: isEnabled && !isActive
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (isLoading)
                  SizedBox.square(
                    dimension: 12,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.6,
                      color: foreground,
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

class _ThemeButton extends StatelessWidget {
  const _ThemeButton();

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return OutlinedButton.icon(
      onPressed: () => context.read<ThemeController>().toggle(brightness),
      style: OutlinedButton.styleFrom(
        foregroundColor: colors.onAppBar,
        side: BorderSide(color: colors.onAppBar.withValues(alpha: 0.35)),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        minimumSize: const Size(0, 44),
      ),
      icon: Icon(
        isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
        size: 18,
      ),
      label: Text(isDark ? 'Modo claro' : 'Modo escuro'),
    );
  }
}
