import 'package:cleanstack/features/backlog/controllers/backlog_controller.dart';
import 'package:cleanstack/features/backlog/views/backlog_view.dart';
import 'package:cleanstack/features/dashboard/views/dashboard_view.dart';
import 'package:cleanstack/shared/widgets/app_bottom_bar.dart';
import 'package:cleanstack/shared/widgets/app_nav_bar.dart';
import 'package:cleanstack/shared/widgets/app_top_bar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Tela principal com as abas Lista e Painel. As duas leem o mesmo
/// `BacklogController`, e o Painel só abre depois que a Lista carregou.
class HomeView extends StatefulWidget {
  const HomeView({super.key});

  static String route = '/home';

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  // Aba aberta: só estado de navegação, sem regra de negócio.
  AppSection _section = AppSection.backlog;

  void _select(AppSection section) {
    if (section != _section) setState(() => _section = section);
  }

  @override
  Widget build(BuildContext context) {
    final backlog = context.watch<BacklogController>();
    void onBacklogTap() => _select(AppSection.backlog);
    void onAddTap() => BacklogView.openForm(context, backlog);
    final onDashboardTap = backlog.isReady
        ? () => _select(AppSection.dashboard)
        : null;
    // Telas largas (web) trocam a barra inferior pela navegação no topo.
    final isWide = AppLayout.isWide(context);

    return Scaffold(
      appBar: isWide
          ? AppNavBar(
              current: _section,
              onBacklogTap: onBacklogTap,
              onDashboardTap: onDashboardTap,
              isDashboardLoading: backlog.isLoading,
              onAddTap: onAddTap,
            )
          : const AppTopBar(),
      bottomNavigationBar: isWide
          ? null
          : AppBottomBar(
              current: _section,
              onBacklogTap: onBacklogTap,
              onAddTap: onAddTap,
              isDashboardLoading: backlog.isLoading,
              onDashboardTap: onDashboardTap,
            ),
      // As duas abas ficam montadas, então cada uma guarda a própria rolagem.
      body: IndexedStack(
        index: _section.index,
        children: [
          const BacklogView(),
          DashboardView(onSeeBacklog: onBacklogTap),
        ],
      ),
    );
  }
}
