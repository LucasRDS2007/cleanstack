import 'dart:math';

import 'package:cleanstack/features/backlog/controllers/backlog_controller.dart';
import 'package:cleanstack/features/backlog/models/debt_model.dart';
import 'package:cleanstack/features/dashboard/controllers/dashboard_controller.dart';
import 'package:cleanstack/features/dashboard/models/dashboard_model.dart';
import 'package:cleanstack/features/dashboard/views/widgets/aging_breakdown.dart';
import 'package:cleanstack/features/dashboard/views/widgets/dashboard_section.dart';
import 'package:cleanstack/features/dashboard/views/widgets/flow_chart.dart';
import 'package:cleanstack/features/dashboard/views/widgets/priority_bar.dart';
import 'package:cleanstack/features/dashboard/views/widgets/stat_card.dart';
import 'package:cleanstack/shared/theme/app_colors.dart';
import 'package:cleanstack/shared/widgets/empty_state.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Aba Painel. Calcula tudo a partir das dívidas que a Lista já carregou.
class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  static const double _maxContentWidth = 720;

  @override
  Widget build(BuildContext context) {
    final debts = context.select<BacklogController, List<DebtModel>>(
      (controller) => controller.debts,
    );
    final model = context.read<DashboardController>().modelFor(debts);
    final colors = AppColors.of(context);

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
            onRefresh: context.read<BacklogController>().load,
            color: colors.secondary,
            backgroundColor: colors.surface,
            child: model.isEmpty
                ? const CustomScrollView(
                    physics: AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: EmptyState(
                          icon: Icons.bar_chart_rounded,
                          title: 'Nada para mostrar ainda',
                          message:
                              'Os números aparecem aqui quando houver '
                              'dívidas cadastradas.',
                        ),
                      ),
                    ],
                  )
                : ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(gutter, 14, gutter, 24),
                    children: _sections(context, model),
                  ),
          );
        },
      ),
    );
  }

  List<Widget> _sections(BuildContext context, DashboardModel model) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final highestSystem = model.bySystem.fold(
      0,
      (top, system) => max(top, system.count),
    );
    final growth = model.growth;

    return [
      Semantics(
        header: true,
        child: Text(
          'Painel',
          style: textTheme.headlineSmall?.copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
        ),
      ),
      const SizedBox(height: 2),
      Text(
        'Calculado das ${model.total} '
        '${model.total == 1 ? 'dívida já carregada' : 'dívidas já carregadas'}'
        ' na lista.',
        style: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
      ),
      const SizedBox(height: 14),
      _StatGrid(
        cards: [
          StatCard(
            label: 'Abertas',
            value: model.open,
            caption: '${model.total} no total',
            accent: colors.primary,
            highlighted: true,
          ),
          StatCard(
            label: 'Críticas abertas',
            value: model.criticalOpen,
            caption: model.criticalOpen == 0
                ? 'nenhuma agora'
                : 'tratar primeiro',
            accent: colors.priorityCritical,
          ),
          StatCard(
            label: 'Paradas há +${DashboardController.staleDays} dias',
            value: model.staleOpen,
            caption: '${model.stalePercent}% das abertas',
          ),
          StatCard(
            label: 'Resolvidas em 30 dias',
            value: model.resolvedLast30Days,
            caption: 'últimos 30 dias',
          ),
        ],
      ),
      const SizedBox(height: 12),
      DashboardSection(
        title: 'Abertas por prioridade',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (model.open == 0)
              Text(
                'Nenhuma dívida aberta.',
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                ),
              )
            else
              PriorityBar(
                counts: model.openByPriority,
                height: 30,
                showCounts: true,
              ),
            const SizedBox(height: 12),
            const PriorityLegend(),
          ],
        ),
      ),
      const SizedBox(height: 12),
      DashboardSection(
        title: 'Tempo parado',
        trailing: Text(
          'média ${model.averageOpenDays} dias',
          style: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
        ),
        description: 'Há quanto tempo as dívidas abertas estão sem solução.',
        child: AgingBreakdown(buckets: model.ageBuckets, oldest: model.oldest),
      ),
      const SizedBox(height: 12),
      DashboardSection(
        title: 'Criadas × resolvidas',
        trailing: Text(
          switch (growth) {
            > 0 => 'Crescendo: +$growth',
            < 0 => 'Diminuindo: $growth',
            _ => 'Estável',
          },
          style: textTheme.bodyMedium?.copyWith(
            color: switch (growth) {
              > 0 => colors.error,
              < 0 => colors.success,
              _ => colors.textSecondary,
            },
            fontWeight: FontWeight.w800,
          ),
        ),
        description:
            'Por mês, nos últimos ${DashboardController.monthCount} meses. Se '
            'as criadas passam das resolvidas, a dívida está crescendo.',
        child: FlowChart(months: model.months),
      ),
      if (model.bySystem.isNotEmpty) ...[
        const SizedBox(height: 12),
        DashboardSection(
          title: 'Abertas por sistema',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, system) in model.bySystem.indexed) ...[
                if (index > 0) const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        system.system,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${system.count}',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                PriorityBar(
                  counts: system.byPriority,
                  fraction: system.count / highestSystem,
                  height: 10,
                ),
              ],
            ],
          ),
        ),
      ],
    ];
  }
}

/// Os quatro indicadores em duas colunas, com a mesma altura por linha. Em
/// telas estreitas ou com fonte grande, uma coluna só.
class _StatGrid extends StatelessWidget {
  const _StatGrid({required this.cards});

  final List<Widget> cards;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        if (constraints.maxWidth / scale < 300) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: cards,
          );
        }
        return Column(
          spacing: 12,
          children: [
            for (var i = 0; i < cards.length; i += 2)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    Expanded(child: cards[i]),
                    Expanded(
                      child: i + 1 < cards.length
                          ? cards[i + 1]
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
