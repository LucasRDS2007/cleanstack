import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Título da tela, botão de filtros e campo de busca.
class BacklogHeader extends StatelessWidget {
  const BacklogHeader({
    super.key,
    required this.searchController,
    required this.hasQuery,
    required this.filterCount,
    required this.onSearch,
    required this.onClearSearch,
    required this.onFilterTap,
  });

  final TextEditingController searchController;
  final bool hasQuery;
  final int filterCount;
  final ValueChanged<String> onSearch;
  final VoidCallback onClearSearch;

  /// Nulo enquanto não há dívidas para filtrar.
  final VoidCallback? onFilterTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: color, width: width),
        );

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  'Dívidas',
                  style: textTheme.headlineSmall?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
              ),
            ),
            _FilterButton(count: filterCount, onTap: onFilterTap),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: searchController,
          onChanged: onSearch,
          onTapOutside: (_) => FocusScope.of(context).unfocus(),
          textInputAction: TextInputAction.search,
          style: textTheme.bodyLarge?.copyWith(color: colors.textPrimary),
          cursorColor: colors.secondary,
          decoration: InputDecoration(
            hintText: 'Buscar dívida',
            hintStyle: textTheme.bodyLarge?.copyWith(
              color: colors.textSecondary,
            ),
            prefixIcon: Icon(Icons.search_rounded, color: colors.textSecondary),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 44,
              minHeight: 48,
            ),
            suffixIcon: hasQuery
                ? IconButton(
                    tooltip: 'Limpar busca',
                    onPressed: onClearSearch,
                    icon: Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: colors.textSecondary,
                    ),
                  )
                : null,
            filled: true,
            fillColor: colors.surface,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            enabledBorder: border(colors.border),
            focusedBorder: border(colors.secondary, 1.5),
          ),
        ),
      ],
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.count, required this.onTap});

  final int count;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Semantics(
      button: true,
      enabled: onTap != null,
      label: switch (count) {
        0 => 'Filtros',
        1 => 'Filtros, 1 ativo',
        _ => 'Filtros, $count ativos',
      },
      onTap: onTap,
      excludeSemantics: true,
      child: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        backgroundColor: colors.primary,
        textColor: colors.onPrimary,
        child: Material(
          color: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: colors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox.square(
              dimension: 48,
              child: Icon(Icons.filter_list_rounded, color: colors.textPrimary),
            ),
          ),
        ),
      ),
    );
  }
}
