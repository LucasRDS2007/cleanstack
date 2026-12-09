import 'package:cleanstack/features/backlog/models/debt_mock.dart';
import 'package:cleanstack/features/backlog/models/debt_model.dart';
import 'package:cleanstack/shared/utils.dart';
import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

/// Estado e regras da lista de dívidas: carregamento, busca, filtros, mudança
/// de status, agrupamento por faixa e cards expandidos.
class BacklogController extends ChangeNotifier {
  /// Espera simulada, longa de propósito para testar o skeleton.
  static const Duration _mockDelay = Duration(seconds: 3);

  final TextEditingController searchController = TextEditingController();

  final Set<DebtPriority> _selectedPriorities = {};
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
  bool get hasQuery => _query.isNotEmpty;
  bool get hasDraft => _draft.isNotEmpty;

  /// Quantas opções do dialog estão ativas. Não conta a busca nem os chips.
  int get filterCount => _filter.length;

  /// Opções do dialog que atendem à busca, tiradas das dívidas carregadas.
  /// Campos sem opções ficam de fora.
  Map<DebtFilterField, List<String>> get filterOptions {
    final groups = <DebtFilterField, List<String>>{};
    for (final field in DebtFilterField.values) {
      final values = field == DebtFilterField.status
          ? [for (final status in DebtStatus.values) status.label]
          : ({for (final debt in _debts) ?field.valueOf(debt)}.toList()
              ..sort());
      final options = values
          .where((value) => Utils.slug(value).contains(_optionQuery))
          .toList();
      if (options.isNotEmpty) groups[field] = options;
    }
    return groups;
  }

  bool isInDraft(DebtFilterField field, String value) =>
      _draft.contains((field, value));

  bool isSelected(DebtPriority priority) =>
      _selectedPriorities.contains(priority);

  bool isExpanded(String id) => _expandedIds.contains(id);

  /// Total da faixa no chip. Considera a busca e os filtros, mas não os
  /// chips marcados. É `null` enquanto não há dados carregados.
  int? countOf(DebtPriority priority) => hasDebts
      ? _results.where((debt) => debt.priority == priority).length
      : null;

  /// Dívidas visíveis por faixa, da mais urgente para a menos urgente.
  /// Faixas sem itens ficam de fora.
  Map<DebtPriority, List<DebtModel>> get groups {
    final results = _results.toList();
    final groups = <DebtPriority, List<DebtModel>>{};
    for (final priority in DebtPriority.values) {
      if (_selectedPriorities.isNotEmpty && !isSelected(priority)) continue;
      final debts = results.where((d) => d.priority == priority).toList();
      if (debts.isNotEmpty) groups[priority] = debts;
    }
    return groups;
  }

  Future<void> load() async {
    _isLoading = _debts.isEmpty;
    _errorMessage = null;
    notifyListeners();

    try {
      _debts = await _fetchDebts();
    } catch (_) {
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

  void togglePriority(DebtPriority priority) {
    if (!_selectedPriorities.remove(priority)) {
      _selectedPriorities.add(priority);
    }
    notifyListeners();
  }

  void toggleExpanded(String id) {
    if (!_expandedIds.remove(id)) _expandedIds.add(id);
    notifyListeners();
  }

  /// Prepara o dialog com os filtros que já estão aplicados.
  void startDraft() {
    _draft = {..._filter};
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

  void applyDraft() {
    _filter = {..._draft};
    notifyListeners();
  }

  /// Muda o status da dívida. Qualquer status pode ir para qualquer outro.
  /// Retorna a mensagem de erro, ou `null` se deu certo.
  Future<String?> changeStatus(DebtModel debt, DebtStatus status) async {
    if (status == debt.status) return null;
    try {
      final updated = await _patchStatus(debt, status);
      _debts = [
        for (final item in _debts) item.id == updated.id ? updated : item,
      ];
    } catch (_) {
      return 'Não foi possível mudar o status. Tente novamente.';
    }
    if (!_isDisposed) notifyListeners();
    return null;
  }

  /// Abre o link fora do app. Retorna `false` se não for possível.
  Future<bool> openLink(Uri link) async {
    try {
      return await launchUrl(link, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  /// Limpa a busca, os filtros e as prioridades marcadas.
  void clearFilters() {
    searchController.clear();
    _query = '';
    _filter = {};
    _selectedPriorities.clear();
    notifyListeners();
  }

  /// Busca em título e descrição, como o parâmetro `q` do contrato. O slug
  /// faz a comparação ignorar acentos e maiúsculas.
  bool _matchesQuery(DebtModel debt) =>
      _query.isEmpty ||
      Utils.slug(debt.title).contains(_query) ||
      Utils.slug(debt.description ?? '').contains(_query);

  /// Basta atender a uma opção de cada campo, mas em todos os campos marcados.
  bool _matchesFilter(DebtModel debt) => DebtFilterField.values.every(
    (field) =>
        !_filter.any((option) => option.$1 == field) ||
        _filter.contains((field, field.valueOf(debt))),
  );

  Iterable<DebtModel> get _results =>
      _debts.where((debt) => _matchesQuery(debt) && _matchesFilter(debt));

  // Simula o GET /debts. Trocar pela chamada ao HttpClient na integração.
  Future<List<DebtModel>> _fetchDebts() async {
    await Future<void>.delayed(_mockDelay);
    // Ao atualizar, mantém as mudanças de status feitas em memória.
    return hasDebts ? _debts : debtMock.map(DebtModel.fromJson).toList();
  }

  // Simula o PATCH /debts/{id}/status.
  Future<DebtModel> _patchStatus(DebtModel debt, DebtStatus status) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return debt.copyWith(status: status, updatedAt: DateTime.now().toUtc());
  }

  @override
  void dispose() {
    _isDisposed = true;
    searchController.dispose();
    super.dispose();
  }
}
