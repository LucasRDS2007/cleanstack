import 'dart:math';

import 'package:cleanstack/features/backlog/controllers/backlog_controller.dart';
import 'package:cleanstack/features/backlog/models/debt_model.dart';
import 'package:cleanstack/features/backlog/views/widgets/backlog_header.dart';
import 'package:cleanstack/features/backlog/views/widgets/backlog_skeleton.dart';
import 'package:cleanstack/features/backlog/views/widgets/debt_card.dart';
import 'package:cleanstack/features/backlog/views/widgets/filter_form.dart';
import 'package:cleanstack/features/backlog/views/widgets/priority_chips.dart';
import 'package:cleanstack/features/backlog/views/widgets/priority_group_header.dart';
import 'package:cleanstack/features/backlog/views/widgets/status_picker.dart';
import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:cleanstack/shared/widgets/app_bottom_bar.dart';
import 'package:cleanstack/shared/widgets/app_dialog.dart';
import 'package:cleanstack/shared/widgets/app_top_bar.dart';
import 'package:cleanstack/shared/widgets/empty_state.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class BacklogView extends StatelessWidget {
  const BacklogView({super.key});

  static String route = '/backlog';

  static const double _maxContentWidth = 720;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<BacklogController>();
    final colors = AppColors.of(context);

    return Scaffold(
      appBar: const AppTopBar(),
      bottomNavigationBar: const AppBottomBar(current: AppSection.backlog),
      body: SafeArea(
        top: false,
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Centraliza o conteúdo em telas largas.
            final gutter = max(
              16.0,
              (constraints.maxWidth - _maxContentWidth) / 2,
            );

            return RefreshIndicator(
              onRefresh: controller.load,
              color: colors.secondary,
              backgroundColor: colors.surface,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(gutter, 14, gutter, 4),
                    sliver: SliverToBoxAdapter(
                      child: BacklogHeader(
                        searchController: controller.searchController,
                        hasQuery: controller.hasQuery,
                        filterCount: controller.filterCount,
                        onSearch: controller.search,
                        onClearSearch: controller.clearSearch,
                        onFilterTap: controller.hasDebts
                            ? () => _openFilters(context, controller)
                            : null,
                      ),
                    ),
                  ),
                  PinnedHeaderSliver(
                    child: ColoredBox(
                      color: colors.background,
                      child: PriorityChips(
                        padding: EdgeInsets.symmetric(
                          horizontal: gutter,
                          vertical: 8,
                        ),
                        countOf: controller.countOf,
                        isSelected: controller.isSelected,
                        onToggle: controller.togglePriority,
                      ),
                    ),
                  ),
                  ..._buildContent(context, controller, gutter),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _openFilters(BuildContext context, BacklogController controller) {
    var draft = controller.filter;
    AppDialog.show(
      context,
      title: 'Filtrar dívidas',
      confirmLabel: 'Aplicar',
      onConfirm: () async {
        controller.applyFilter(draft);
        return null;
      },
      child: FilterForm(
        initial: draft,
        systems: controller.systems,
        assignees: controller.assignees,
        onChanged: (filter) => draft = filter,
      ),
    );
  }

  Future<void> _changeStatus(
    BuildContext context,
    BacklogController controller,
    DebtModel debt,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    var draft = debt.status;
    final confirmed = await AppDialog.show(
      context,
      title: 'Mudar status',
      message: debt.title,
      confirmLabel: 'Salvar',
      onConfirm: () => controller.changeStatus(debt, draft),
      child: StatusPicker(
        initial: draft,
        onChanged: (status) => draft = status,
      ),
    );
    if (!confirmed || draft == debt.status) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Status alterado para "${draft.label}".')),
      );
  }

  Future<void> _openLink(
    BuildContext context,
    BacklogController controller,
    Uri link,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    if (await controller.openLink(link)) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Não foi possível abrir o link.')),
      );
  }

  List<Widget> _buildContent(
    BuildContext context,
    BacklogController controller,
    double gutter,
  ) {
    if (controller.isLoading) {
      return [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(gutter, 8, gutter, 16),
          sliver: const SliverToBoxAdapter(child: BacklogSkeleton()),
        ),
      ];
    }

    final errorMessage = controller.errorMessage;
    if (errorMessage != null) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyState(
            icon: Icons.cloud_off_rounded,
            title: 'Algo deu errado',
            message: errorMessage,
            actionLabel: 'Tentar novamente',
            onAction: controller.load,
          ),
        ),
      ];
    }

    if (!controller.hasDebts) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyState(
            icon: Icons.layers_outlined,
            title: 'Nenhuma dívida por aqui',
            message: 'As dívidas cadastradas aparecem nesta lista.',
          ),
        ),
      ];
    }

    final groups = controller.groups;
    if (groups.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyState(
            icon: Icons.search_off_rounded,
            title: 'Nenhum resultado',
            message: 'Tente outro termo ou ajuste os filtros.',
            actionLabel: 'Limpar filtros',
            onAction: controller.clearFilters,
          ),
        ),
      ];
    }

    return [
      for (final MapEntry(key: priority, value: debts) in groups.entries) ...[
        SliverPadding(
          key: ValueKey('header-${priority.name}'),
          padding: EdgeInsets.fromLTRB(gutter, 8, gutter, 8),
          sliver: SliverToBoxAdapter(
            child: PriorityGroupHeader(priority: priority, count: debts.length),
          ),
        ),
        SliverPadding(
          key: ValueKey('list-${priority.name}'),
          padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 8),
          sliver: SliverList.separated(
            itemCount: debts.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, index) {
              final debt = debts[index];
              return DebtCard(
                key: ValueKey(debt.id),
                debt: debt,
                isExpanded: controller.isExpanded(debt.id),
                onToggle: () => controller.toggleExpanded(debt.id),
                onOpenLink: (link) => _openLink(context, controller, link),
                onChangeStatus: () => _changeStatus(context, controller, debt),
              );
            },
          ),
        ),
      ],
      const SliverToBoxAdapter(child: SizedBox(height: 8)),
    ];
  }
}
