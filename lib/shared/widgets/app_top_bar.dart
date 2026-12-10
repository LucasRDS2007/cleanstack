import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:cleanstack/shared/theme/theme_controller.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Barra superior do app. Sem [title], mostra a marca e o menu. Com ele,
/// é a barra de uma tela interna: voltar, título e o ícone da marca.
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({super.key, this.title});

  final String? title;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    if (title != null) {
      return AppBar(
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          tooltip: 'Voltar',
          // maybePop respeita o PopScope da tela.
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        ),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.of(context).onAppBar,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          ExcludeSemantics(
            child: Image.asset(
              'assets/images/figure.png',
              width: 40,
              height: 40,
              cacheWidth: 160,
              filterQuality: FilterQuality.medium,
            ),
          ),
          const SizedBox(width: 8),
        ],
      );
    }

    return AppBar(
      automaticallyImplyLeading: false,
      centerTitle: false,
      titleSpacing: 12,
      title: const AppBrand(),
      actions: const [_Menu(), SizedBox(width: 4)],
    );
  }
}

/// Logo do Cleanstack: a figura e o nome.
class AppBrand extends StatelessWidget {
  const AppBrand({super.key});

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
