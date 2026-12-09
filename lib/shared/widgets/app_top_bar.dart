import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:cleanstack/shared/theme/theme_controller.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Barra superior com a marca e o menu do app.
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      centerTitle: false,
      titleSpacing: 12,
      title: const _Brand(),
      actions: const [_Menu(), SizedBox(width: 4)],
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Cleanstack',
      image: true,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            'assets/images/figure.png',
            width: 40,
            height: 40,
            cacheWidth: 160,
            filterQuality: FilterQuality.medium,
          ),
          // Compensa a margem transparente do PNG.
          Transform.translate(
            offset: const Offset(-6, 2),
            child: Image.asset(
              'assets/images/typography.png',
              width: 144,
              height: 36,
              cacheWidth: 576,
              filterQuality: FilterQuality.medium,
            ),
          ),
        ],
      ),
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu();

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return PopupMenuButton<void>(
      tooltip: 'Abrir menu',
      icon: const Icon(Icons.menu_rounded),
      color: colors.surface,
      surfaceTintColor: Colors.transparent,
      position: PopupMenuPosition.under,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colors.border),
      ),
      itemBuilder: (_) => [
        PopupMenuItem<void>(
          onTap: () => context.read<ThemeController>().toggle(brightness),
          child: Row(
            children: [
              Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                size: 20,
                color: colors.textPrimary,
              ),
              const SizedBox(width: 12),
              Flexible(child: Text(isDark ? 'Tema claro' : 'Tema escuro')),
            ],
          ),
        ),
      ],
    );
  }
}
