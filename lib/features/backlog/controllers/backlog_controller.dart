import 'package:cleanstack/features/backlog/models/debt_model.dart';
import 'package:cleanstack/features/backlog/models/debt_service.dart';
import 'package:cleanstack/shared/utils.dart';
import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

/// Estado e regras da lista de dívidas: carregamento, busca, filtros, mudança
/// de status, agrupamento por faixa e cards expandidos.
class BacklogController extends ChangeNotifier {
  BacklogController({DebtService? debtService})
    : _debtService = debtService ?? DebtService.current;

  final DebtService _debtService;

  final TextEditingController searchController = TextEditingController();

  /// Chips marcados. Vazio mostra todas as faixas, menos as concluídas.
  final Set<DebtGroup> _selectedGroups = {};

  /// "Concluída" no dialog e o chip Concluídas são o mesmo estado: ele não
  /// fica em [_filter], e sim em [_selectedGroups].
  static final DebtFilterOption _doneOption = (
    DebtFilterField.status,
    DebtStatus.done.label,
  );
  final Set<String> _expandedIds = {};

  List<DebtModel> _debts = const [];
  String _query = '';
  Set<DebtFilterOption> _filter = {};

  /// Seleção em edição no dialog. Só vale para a lista depois de aplicada.
  Set<DebtFilterOption> _draft = {};
  String _optionQuery = '';
  bool _isLoading = false;
  String? _errorMessage;
  bool _isDisposed = false;

  /// Verdadeiro só quando ainda não há itens para mostrar. Ao puxar para
  /// atualizar, a lista atual continua visível.
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasDebts => _debts.isNotEmpty;

  /// Todas as dívidas carregadas, sem busca nem filtros. Uma lista nova a
  /// cada mudança, então dá para comparar com `identical`.
  List<DebtModel> get debts => _debts;

  /// Carregou sem erro. O Painel só abre a partir daí.
  bool get isReady => !_isLoading && _errorMessage == null;
  bool get hasQuery => _query.isNotEmpty;
  bool get hasDraft => _draft.isNotEmpty;

  /// Se há busca, filtro ou chip marcado restringindo a lista.
  bool get hasActiveFilters =>
      _query.isNotEmpty || _filter.isNotEmpty || _selectedGroups.isNotEmpty;

  bool get _showsDone => isSelected(DebtGroup.done);

  bool get _hasStatusFilter =>
      _filter.any((option) => option.$1 == DebtFilterField.status);

  /// Quantas opções do dialog estão ativas, incluindo "Concluída". Não conta
  /// a busca nem os chips de prioridade.
  int get filterCount => _filter.length + (_showsDone ? 1 : 0);

  /// Opções do dialog que atendem à busca, tiradas das dívidas carregadas.
  /// Campos sem opções ficam de fora.
  Map<DebtFilterField, List<String>> get filterOptions {
    final groups = <DebtFilterField, List<String>>{};
    for (final field in DebtFilterField.values) {
      final options = optionsOf(
        field,
      ).where((value) => Utils.slug(value).contains(_optionQuery)).toList();
      if (options.isNotEmpty) groups[field] = options;
    }
    return groups;
  }

  /// Valores de [field] nas dívidas carregadas, em ordem alfabética. O status
  /// sempre tem as três opções.
  List<String> optionsOf(DebtFilterField field) =>
      field == DebtFilterField.status
      ? [for (final status in DebtStatus.values) status.label]
      : ({for (final debt in _debts) ?field.valueOf(debt)}.toList()..sort());

  /// Opção marcada em [field] para os selects da barra lateral da web. Nulo
  /// ("Todos") quando não há nenhuma ou quando o dialog marcou mais de uma.
  String? selectedOf(DebtFilterField field) {
    final values = [
      for (final (option, value) in _filter)
        if (option == field) value,
      if (field == DebtFilterField.status && _showsDone) DebtStatus.done.label,
    ];
    return values.length == 1 ? values.single : null;
  }

  /// Marca só [value] em [field]; `null` volta para "Todos". Em Status,
  /// "Concluída" é o chip Concluídas, como no dialog.
  void selectFilter(DebtFilterField field, String? value) {
    _filter = {
      for (final option in _filter)
        if (option.$1 != field) option,
    };
    var selected = value;
    if (field == DebtFilterField.status) {
      _selectedGroups.remove(DebtGroup.done);
      if (selected == DebtStatus.done.label) {
        _selectedGroups.add(DebtGroup.done);
        selected = null;
      }
    }
    if (selected != null) _filter.add((field, selected));
    notifyListeners();
  }

  bool isInDraft(DebtFilterField field, String value) =>
      _draft.contains((field, value));

  bool isSelected(DebtGroup group) => _selectedGroups.contains(group);

  bool isExpanded(String id) => _expandedIds.contains(id);

  /// Total do grupo no chip. Considera a busca e os filtros, mas não os
  /// chips marcados. É `null` enquanto não há dados carregados.
  int? countOf(DebtGroup group) => hasDebts
      ? _results.where((debt) => DebtGroup.of(debt) == group).length
      : null;

  /// Dívidas visíveis por grupo, com as concluídas primeiro. Grupos sem itens
  /// ficam de fora.
  Map<DebtGroup, List<DebtModel>> get groups {
    final results = _results.toList();
    final groups = <DebtGroup, List<DebtModel>>{};
    for (final group in DebtGroup.values) {
      if (!_isVisible(group)) continue;
      final debts = results.where((d) => DebtGroup.of(d) == group).toList();
      if (debts.isNotEmpty) groups[group] = debts;
    }
    return groups;
  }

  /// Concluídas só aparecem com o chip (ou o status no dialog). As faixas
  /// seguem os chips marcados; sem nenhum, aparecem todas, a não ser que só
  /// as concluídas tenham sido pedidas.
  bool _isVisible(DebtGroup group) {
    if (group == DebtGroup.done) return _showsDone;
    final priorities = _selectedGroups.difference({DebtGroup.done});
    if (priorities.isNotEmpty) return priorities.contains(group);
    return !_showsDone || _hasStatusFilter;
  }

  Future<void> load() async {
    _isLoading = _debts.isEmpty;
    _errorMessage = null;
    notifyListeners();

    try {
      _debts = _sorted(await _debtService.list());
    } catch (error) {
      debugPrint('Falha ao carregar as dívidas: $error');
      _errorMessage = 'Não foi possível carregar as dívidas.';
    }

    if (_isDisposed) return;
    _isLoading = false;
    notifyListeners();
  }

  void search(String value) {
    final query = Utils.slug(value);
    if (query == _query) return;
    _query = query;
    notifyListeners();
  }

  void clearSearch() {
    searchController.clear();
    search('');
  }

  void toggleGroup(DebtGroup group) {
    if (!_selectedGroups.remove(group)) _selectedGroups.add(group);
    notifyListeners();
  }

  void toggleExpanded(String id) {
    if (!_expandedIds.remove(id)) _expandedIds.add(id);
    notifyListeners();
  }

  /// Prepara o dialog com os filtros aplicados e o estado do chip Concluídas.
  void startDraft() {
    _draft = {..._filter, if (_showsDone) _doneOption};
    _optionQuery = '';
  }

  void toggleDraft(DebtFilterField field, String value) {
    final option = (field, value);
    if (!_draft.remove(option)) _draft.add(option);
    notifyListeners();
  }

  void clearDraft() {
    _draft.clear();
    notifyListeners();
  }

  void searchFilterOptions(String value) {
    _optionQuery = Utils.slug(value);
    notifyListeners();
  }

  /// Aplica o dialog. "Concluída" liga ou desliga o chip Concluídas.
  void applyDraft() {
    _filter = {..._draft}..remove(_doneOption);
    if (_draft.contains(_doneOption)) {
      _selectedGroups.add(DebtGroup.done);
    } else {
      _selectedGroups.remove(DebtGroup.done);
    }
    notifyListeners();
  }

  /// Muda o status da dívida. Qualquer status pode ir para qualquer outro.
  /// Retorna a mensagem de erro, ou `null` se deu certo.
  Future<String?> changeStatus(DebtModel debt, DebtStatus status) async {
    if (status == debt.status) return null;
    try {
      final updated = await _debtService.updateStatus(debt, status);
      _debts = [
        for (final item in _debts) item.id == updated.id ? updated : item,
      ];
    } catch (error) {
      debugPrint('Falha ao mudar o status de ${debt.id}: $error');
      return 'Não foi possível mudar o status. Tente novamente.';
    }
    if (!_isDisposed) notifyListeners();
    return null;
  }

  /// Coloca na lista a dívida salva no formulário, nova ou editada, na
  /// posição do score dela. Empates mantêm a ordem atual.
  void upsert(DebtModel debt) {
    final debts = [
      for (final item in _debts)
        if (item.id != debt.id) item,
    ];
    final index = debts.indexWhere((item) => item.score < debt.score);
    debts.insert(index == -1 ? debts.length : index, debt);
    _debts = debts;
    notifyListeners();
  }

  /// Abre o link fora do app. Retorna `false` se não for possível.
  Future<bool> openLink(Uri link) async {
    try {
      return await launchUrl(link, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  /// Limpa a busca, os filtros e os chips marcados.
  void clearFilters() {
    searchController.clear();
    _query = '';
    _filter = {};
    _selectedGroups.clear();
    notifyListeners();
  }

  /// Busca em título e descrição, como o parâmetro `q` do contrato. O slug
  /// faz a comparação ignorar acentos e maiúsculas.
  bool _matchesQuery(DebtModel debt) =>
      _query.isEmpty ||
      Utils.slug(debt.title).contains(_query) ||
      Utils.slug(debt.description ?? '').contains(_query);

  /// Basta atender a uma opção de cada campo, mas em todos os campos marcados.
  /// O status não vale para as concluídas: quem as mostra é o chip.
  bool _matchesFilter(DebtModel debt) => DebtFilterField.values.every(
    (field) =>
        (field == DebtFilterField.status && debt.status == DebtStatus.done) ||
        !_filter.any((option) => option.$1 == field) ||
        _filter.contains((field, field.valueOf(debt))),
  );

  Iterable<DebtModel> get _results =>
      _debts.where((debt) => _matchesQuery(debt) && _matchesFilter(debt));

  /// Ordem do contrato: score decrescente e, no empate, a mais nova primeiro.
  /// Refeita aqui para não depender de o backend já mandar ordenado.
  static List<DebtModel> _sorted(List<DebtModel> debts) => [...debts]
    ..sort(
      (a, b) => switch (b.score.compareTo(a.score)) {
        0 => b.createdAt.compareTo(a.createdAt),
        final order => order,
      },
    );

  @override
  void dispose() {
    _isDisposed = true;
    searchController.dispose();
    super.dispose();
  }
}
