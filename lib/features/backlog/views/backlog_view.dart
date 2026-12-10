import 'dart:math';

import 'package:cleanstack/features/backlog/controllers/backlog_controller.dart';
import 'package:cleanstack/features/backlog/models/debt_model.dart';
import 'package:cleanstack/features/backlog/views/widgets/backlog_header.dart';
import 'package:cleanstack/features/backlog/views/widgets/backlog_skeleton.dart';
import 'package:cleanstack/features/backlog/views/widgets/debt_card.dart';
import 'package:cleanstack/features/backlog/views/widgets/filter_form.dart';
import 'package:cleanstack/features/backlog/views/widgets/filter_sidebar.dart';
import 'package:cleanstack/features/backlog/views/widgets/priority_chips.dart';
import 'package:cleanstack/features/backlog/views/widgets/priority_group_header.dart';
import 'package:cleanstack/features/backlog/views/widgets/status_picker.dart';
import 'package:cleanstack/features/register/views/register_view.dart';
import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:cleanstack/shared/widgets/app_dialog.dart';
import 'package:cleanstack/shared/widgets/app_nav_bar.dart';
import 'package:cleanstack/shared/widgets/empty_state.dart';
import 'package:cleanstack/shared/widgets/page_title.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Aba Lista. A barra superior, a inferior e o Scaffold ficam no `HomeView`.
class BacklogView extends StatelessWidget {
  const BacklogView({super.key});

  static const double _maxContentWidth = 720;
  static const double _sidebarWidth = 280;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<BacklogController>();
    final colors = AppColors.of(context);

    if (AppLayout.isWide(context)) return _buildWide(context, controller);

    return SafeArea(
      top: false,
      bottom: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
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
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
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
                      onToggle: controller.toggleGroup,
                    ),
                  ),
                ),
                ..._buildContent(
                  context,
                  controller,
                  EdgeInsets.symmetric(horizontal: gutter),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Web e telas largas: filtros fixos à esquerda, com rolagem própria, e a
  /// lista à direita. O botão Atualizar faz o papel do puxar para atualizar.
  Widget _buildWide(BuildContext context, BacklogController controller) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final visible = controller.groups.values.fold(
      0,
      (sum, debts) => sum + debts.length,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = max(
          32.0,
          (constraints.maxWidth - AppLayout.wideMaxContentWidth) / 2,
        );
        final side = EdgeInsets.only(left: 28, right: gutter);

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: gutter + _sidebarWidth,
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(gutter, 28, 0, 28),
                child: FilterSidebar(controller: controller),
              ),
            ),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: side + const EdgeInsets.only(top: 28, bottom: 12),
                    sliver: SliverToBoxAdapter(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: PageTitle(
                              title: 'Dívidas técnicas',
                              subtitle: controller.hasDebts
                                  ? '$visible ${visible == 1 ? 'item' : 'itens'}'
                                        ', ordenados pela pontuação de '
                                        'prioridade. Clique em um card para '
                                        'ver os detalhes.'
                                  : 'Ordenadas pela pontuação de prioridade.',
                            ),
                          ),
                          const SizedBox(width: 12),
                          OutlinedButton.icon(
                            onPressed: controller.isLoading
                                ? null
                                : controller.load,
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: colors.border),
                              minimumSize: const Size(0, 40),
                              textStyle: textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            label: const Text('Atualizar'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  ..._buildContent(context, controller, side),
                  const SliverToBoxAdapter(child: SizedBox(height: 20)),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  void _openFilters(BuildContext context, BacklogController controller) {
    controller.startDraft();
    AppDialog.show(
      context,
      title: 'Filtrar dívidas',
      confirmLabel: 'Aplicar',
      onConfirm: () async {
        controller.applyDraft();
        return null;
      },
      child: FilterForm(controller: controller),
    );
  }

  /// Abre o formulário: vazio para cadastrar, ou com [debt] para editar.
  /// Também é usado pelo botão + da barra inferior.
  static Future<void> openForm(
    BuildContext context,
    BacklogController controller, [
    DebtModel? debt,
  ]) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = await Navigator.of(
      context,
    ).pushNamed<Object?>(RegisterView.route, arguments: debt);
    if (saved is! DebtModel) return;

    controller.upsert(saved);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            debt == null ? 'Dívida cadastrada.' : 'Alterações salvas.',
          ),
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

  /// Estados e grupos da lista. [side] é o recuo das laterais.
  List<Widget> _buildContent(
    BuildContext context,
    BacklogController controller,
    EdgeInsets side,
  ) {
    if (controller.isLoading) {
      return [
        SliverPadding(
          padding: side + const EdgeInsets.only(top: 8, bottom: 16),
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
    if (groups.isEmpty && !controller.hasActiveFilters) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyState(
            icon: Icons.task_alt_rounded,
            title: 'Tudo concluído',
            message:
                'Não há dívidas em aberto. As concluídas ficam no chip '
                'Concluídas.',
            actionLabel: 'Ver concluídas',
            onAction: () => controller.toggleGroup(DebtGroup.done),
          ),
        ),
      ];
    }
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
      for (final MapEntry(key: group, value: debts) in groups.entries) ...[
        SliverPadding(
          key: ValueKey('header-${group.name}'),
          padding: side + const EdgeInsets.symmetric(vertical: 8),
          sliver: SliverToBoxAdapter(
            child: PriorityGroupHeader(group: group, count: debts.length),
          ),
        ),
        SliverPadding(
          key: ValueKey('list-${group.name}'),
          padding: side + const EdgeInsets.only(bottom: 8),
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
                onEdit: () => openForm(context, controller, debt),
              );
            },
          ),
        ),
      ],
      const SliverToBoxAdapter(child: SizedBox(height: 8)),
    ];
  }
}
