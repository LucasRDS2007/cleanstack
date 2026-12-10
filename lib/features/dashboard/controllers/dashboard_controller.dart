import 'package:cleanstack/features/backlog/models/debt_model.dart';
import 'package:cleanstack/features/dashboard/models/dashboard_model.dart';

/// Cálculos do Painel. Não faz requisição: usa as dívidas que a Lista já
/// carregou, e o estado continua no `BacklogController`.
class DashboardController {
  /// Acima disso, a dívida aberta conta como parada.
  static const int staleDays = 60;

  /// Meses no gráfico "Criadas × resolvidas", contando o atual.
  static const int monthCount = 6;

  static const int _oldestCount = 3;

  /// Itens do "Tratar primeiro".
  static const int _topCount = 5;

  /// Faixas de "Tempo parado". `max` nulo é a última, sem limite.
  static const List<({String label, int min, int? max})> _ageRanges = [
    (label: '0–30 dias', min: 0, max: 30),
    (label: '31–60 dias', min: 31, max: 60),
    (label: '61–90 dias', min: 61, max: 90),
    (label: '+90 dias', min: 91, max: null),
  ];

  List<DebtModel>? _source;
  DashboardModel? _model;

  /// Números da lista. Só recalcula quando a lista muda.
  DashboardModel modelFor(List<DebtModel> debts) {
    final model = _model;
    if (model != null && identical(debts, _source)) return model;
    _source = debts;
    return _model = calculate(debts, DateTime.now());
  }

  static DashboardModel calculate(List<DebtModel> debts, DateTime now) {
    final open = debts.where((debt) => debt.isOpen).toList();
    int daysOpen(DebtModel debt) => now.difference(debt.createdAt).inDays;

    final resolved = [for (final debt in debts) ?_resolvedAt(debt)];

    final oldest = [...open]
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    final systems = <String, List<DebtModel>>{};
    for (final debt in open) {
      (systems[debt.system] ??= []).add(debt);
    }

    final currentMonth = DateTime(now.year, now.month);
    final months = [
      for (var offset = monthCount - 1; offset >= 0; offset--)
        DateTime(currentMonth.year, currentMonth.month - offset),
    ];

    return DashboardModel(
      total: debts.length,
      open: open.length,
      criticalOpen: open
          .where((debt) => debt.priority == DebtPriority.critical)
          .length,
      staleOpen: open.where((debt) => daysOpen(debt) > staleDays).length,
      resolvedLast30Days: resolved
          .where((date) => now.difference(date).inDays <= 30)
          .length,
      openByPriority: _countByPriority(open),
      averageOpenDays: open.isEmpty
          ? 0
          : (open.map(daysOpen).reduce((a, b) => a + b) / open.length).round(),
      ageBuckets: [
        for (final range in _ageRanges)
          _bucket(
            range.label,
            open.where((debt) {
              final days = daysOpen(debt);
              final max = range.max;
              return days >= range.min && (max == null || days <= max);
            }),
          ),
      ],
      oldest: [
        for (final debt in oldest.take(_oldestCount))
          (debt: debt, days: daysOpen(debt)),
      ],
      months: [
        for (final month in months)
          (
            month: month,
            created: debts
                .where((debt) => _sameMonth(debt.createdAt, month))
                .length,
            resolved: resolved.where((date) => _sameMonth(date, month)).length,
          ),
      ],
      bySystem:
          [
            for (final MapEntry(key: system, value: items) in systems.entries)
              (
                system: system,
                count: items.length,
                byPriority: _countByPriority(items),
              ),
          ]..sort(
            (a, b) => b.count != a.count
                ? b.count.compareTo(a.count)
                : a.system.compareTo(b.system),
          ),
      // Mesma ordem da Lista: score e, no empate, a mais nova.
      topOpen:
          ([...open]..sort(
                (a, b) => b.score != a.score
                    ? b.score.compareTo(a.score)
                    : b.createdAt.compareTo(a.createdAt),
              ))
              .take(_topCount)
              .toList(),
    );
  }

  /// Data de conclusão. Enquanto o backend não envia o `resolvedAt`, usa o
  /// `updatedAt` das concluídas, que erra se ela for editada depois.
  static DateTime? _resolvedAt(DebtModel debt) {
    if (debt.isOpen) return null;
    return debt.resolvedAt ?? debt.updatedAt;
  }

  static AgeBucket _bucket(String label, Iterable<DebtModel> debts) {
    final items = debts.toList();
    return (
      label: label,
      count: items.length,
      byPriority: _countByPriority(items),
    );
  }

  static PriorityCounts _countByPriority(Iterable<DebtModel> debts) => {
    for (final priority in DebtPriority.values)
      priority: debts.where((debt) => debt.priority == priority).length,
  };

  static bool _sameMonth(DateTime date, DateTime month) {
    final local = date.toLocal();
    return local.year == month.year && local.month == month.month;
  }
}
