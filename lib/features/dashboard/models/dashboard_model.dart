import 'package:cleanstack/features/backlog/models/debt_model.dart';

/// Quantas dívidas há em cada faixa de prioridade.
typedef PriorityCounts = Map<DebtPriority, int>;

/// Faixa de "Tempo parado", como "31–60 dias".
typedef AgeBucket = ({String label, int count, PriorityCounts byPriority});

/// Dívida aberta com os dias que está sem solução.
typedef AgingDebt = ({DebtModel debt, int days});

/// Criadas e resolvidas em um mês.
typedef MonthFlow = ({DateTime month, int created, int resolved});

/// Dívidas abertas de um sistema.
typedef SystemLoad = ({String system, int count, PriorityCounts byPriority});

/// Números do Painel, já calculados a partir da lista de dívidas.
class DashboardModel {
  const DashboardModel({
    required this.total,
    required this.open,
    required this.criticalOpen,
    required this.staleOpen,
    required this.resolvedLast30Days,
    required this.openByPriority,
    required this.averageOpenDays,
    required this.ageBuckets,
    required this.oldest,
    required this.months,
    required this.bySystem,
    required this.topOpen,
  });

  /// As abertas de maior score, para o "Tratar primeiro".
  final List<DebtModel> topOpen;

  /// Dívidas carregadas, incluindo as concluídas.
  final int total;
  final int open;
  final int criticalOpen;

  /// Abertas há mais de 60 dias.
  final int staleOpen;
  final int resolvedLast30Days;
  final PriorityCounts openByPriority;

  /// Média de dias sem solução entre as abertas.
  final int averageOpenDays;
  final List<AgeBucket> ageBuckets;

  /// As abertas mais antigas, da mais velha para a mais nova.
  final List<AgingDebt> oldest;

  /// Últimos meses, do mais antigo ao atual.
  final List<MonthFlow> months;

  /// Sistemas com dívidas abertas, do que tem mais para o que tem menos.
  final List<SystemLoad> bySystem;

  bool get isEmpty => total == 0;

  /// Parte das abertas que está parada há mais de 60 dias, de 0 a 100.
  int get stalePercent => open == 0 ? 0 : (staleOpen * 100 / open).round();

  /// Criadas menos resolvidas no período. Positivo: a dívida está crescendo.
  int get growth =>
      months.fold(0, (sum, month) => sum + month.created - month.resolved);
}
