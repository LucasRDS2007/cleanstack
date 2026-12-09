import 'dart:convert';

import 'package:cleanstack/features/backlog/models/debt_model.dart';
import 'package:cleanstack/features/register/models/classification_service.dart';
import 'package:cleanstack/features/register/models/debt_options.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';

/// Notas de 1 a 5 usadas no cálculo do score.
enum DebtRating { impact, risk, effort }

/// Etapas do card "Classificar com IA".
enum AiSuggestionState { idle, loading, applied, failed }

/// Linha do campo de links. [autofocus] é verdadeiro só nas linhas que a
/// pessoa acabou de adicionar.
typedef ReferenceInput = ({
  Key key,
  TextEditingController text,
  bool autofocus,
});

typedef _Ratings = ({int impact, int risk, int effort});

/// Estado e regras do formulário de dívida. Sem [initial], cadastra uma nova
/// (POST); com ela, abre preenchido e edita (PUT).
class RegisterController extends ChangeNotifier {
  RegisterController({
    this.initial,
    ClassificationService? classificationService,
  }) : _classificationService =
           classificationService ?? ClassificationService() {
    final debt = initial;
    if (debt != null) {
      titleController.text = debt.title;
      descriptionController.text = debt.description ?? '';
      componentController.text = debt.component ?? '';
      _system = debt.system;
      _type = debt.type;
      _assignee = debt.assignee;
      _status = debt.status;
      _foundIn = debt.foundIn;
      _ratings = (impact: debt.impact, risk: debt.risk, effort: debt.effort);
      for (final reference in debt.references) {
        _references.add(_newReference(reference));
      }
    }

    _watchText(titleController, 'title');
    _watchText(descriptionController, 'description');
    _watchText(componentController, 'component');
    _initialBody = jsonEncode(_body);
  }

  /// Esperas simuladas, para ver os estados de carregamento.
  static const Duration _saveDelay = Duration(milliseconds: 900);

  /// Dívida em edição, ou `null` no cadastro.
  final DebtModel? initial;

  final ClassificationService _classificationService;

  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController componentController = TextEditingController();
  final FocusNode titleFocus = FocusNode();
  final ScrollController scrollController = ScrollController();

  final List<ReferenceInput> _references = [];
  final Map<String, String> _errors = {};
  final Set<DebtRating> _aiRatings = {};

  late final String _initialBody;
  int _referenceSeed = 0;

  String? _system;
  String? _type;
  DebtAssignee? _assignee;
  DebtStatus _status = DebtStatus.todo;
  String? _foundIn;
  _Ratings _ratings = (impact: 3, risk: 3, effort: 3);

  AiSuggestionState _aiState = AiSuggestionState.idle;
  String? _aiReason;
  _Ratings? _ratingsBeforeAi;
  CancelToken? _aiCancelToken;

  bool _isSaving = false;
  String? _errorMessage;
  bool _isDisposed = false;

  bool get isEditing => initial != null;
  bool get isSaving => _isSaving;

  /// Erro da última tentativa de salvar, fora os erros de campo.
  String? get errorMessage => _errorMessage;

  String? get system => _system;
  String? get type => _type;
  DebtAssignee? get assignee => _assignee;
  DebtStatus get status => _status;
  String? get foundIn => _foundIn;

  List<ReferenceInput> get references => List.unmodifiable(_references);

  /// Links preenchidos, sem contar as linhas vazias.
  int get referenceCount =>
      _references.where((input) => input.text.text.trim().isNotEmpty).length;

  AiSuggestionState get aiState => _aiState;
  String? get aiReason => _aiReason;

  /// A IA só recebe pedidos com título e descrição preenchidos.
  bool get hasSuggestionInput =>
      titleController.text.trim().isNotEmpty &&
      descriptionController.text.trim().isNotEmpty;

  bool get canSuggest =>
      hasSuggestionInput && _aiState != AiSuggestionState.loading && !_isSaving;

  int get score => DebtModel.scoreOf(
    impact: _ratings.impact,
    risk: _ratings.risk,
    effort: _ratings.effort,
  );

  /// Se o formulário mudou desde que foi aberto.
  bool get hasChanges => jsonEncode(_body) != _initialBody;

  /// Na edição, só salva se algo mudou.
  bool get canSave => !_isSaving && (!isEditing || hasChanges);

  /// As opções incluem o valor atual, para a edição não perder um valor que
  /// saiu da lista fixa.
  List<String> get systemOptions => _withCurrent(DebtOptions.systems, _system);
  List<String> get typeOptions => _withCurrent(DebtOptions.types, _type);
  List<String> get foundInOptions =>
      _withCurrent(DebtOptions.foundIn, _foundIn);

  List<DebtAssignee> get assigneeOptions {
    final current = _assignee;
    const options = DebtOptions.assignees;
    if (current == null || options.any((a) => a.name == current.name)) {
      return options;
    }
    return [...options, current];
  }

  /// Erro do campo, com a mesma chave do `fields` do 422 no contrato.
  String? errorOf(String field) => _errors[field];

  int ratingOf(DebtRating rating) => switch (rating) {
    DebtRating.impact => _ratings.impact,
    DebtRating.risk => _ratings.risk,
    DebtRating.effort => _ratings.effort,
  };

  /// Se a nota atual veio da sugestão da IA.
  bool isFromAi(DebtRating rating) => _aiRatings.contains(rating);

  void selectSystem(String? value) => _select('system', () => _system = value);

  void selectType(String? value) => _select('type', () => _type = value);

  void selectAssignee(String? name) => _select(
    'assignee',
    () => _assignee = assigneeOptions
        .where((assignee) => assignee.name == name)
        .firstOrNull,
  );

  void selectFoundIn(String? value) =>
      _select('foundIn', () => _foundIn = value);

  void selectStatus(DebtStatus value) =>
      _select('status', () => _status = value);

  /// Nota escolhida à mão: deixa de contar como sugestão da IA.
  void setRating(DebtRating rating, int value) {
    _ratings = (
      impact: rating == DebtRating.impact ? value : _ratings.impact,
      risk: rating == DebtRating.risk ? value : _ratings.risk,
      effort: rating == DebtRating.effort ? value : _ratings.effort,
    );
    _aiRatings.remove(rating);
    _errors.remove(rating.name);
    notifyListeners();
  }

  void addReference() {
    _references.add(_newReference('', autofocus: true));
    notifyListeners();
  }

  void removeReference(Key key) {
    final index = _references.indexWhere((input) => input.key == key);
    if (index == -1) return;
    final removed = _references.removeAt(index);
    notifyListeners();
    // Descarta depois do frame, quando o campo já saiu da árvore.
    WidgetsBinding.instance.addPostFrameCallback((_) => removed.text.dispose());
  }

  /// Pede a sugestão da IA e aplica nas três notas. "Sugerir de novo" mantém
  /// as notas de antes da primeira sugestão, para o "Desfazer".
  Future<void> suggestClassification() async {
    if (!canSuggest) return;
    if (_aiState != AiSuggestionState.applied) _ratingsBeforeAi = _ratings;
    _aiState = AiSuggestionState.loading;
    notifyListeners();

    final cancelToken = _aiCancelToken = CancelToken();

    try {
      final suggestion = await _classificationService.classify(
        title: titleController.text,
        description: descriptionController.text,
        system: _system,
        component: componentController.text,
        type: _type,
        cancelToken: cancelToken,
      );
      if (_isDisposed) return;
      _ratings = (
        impact: suggestion.impact,
        risk: suggestion.risk,
        effort: suggestion.effort,
      );
      _aiReason = suggestion.reason;
      _aiRatings.addAll(DebtRating.values);
      _aiState = AiSuggestionState.applied;
    } catch (error) {
      if (_isDisposed) return;
      // A pessoa vê sempre a mesma mensagem; o motivo fica só no log.
      debugPrint('Falha na sugestão da IA: $error');
      _aiState = AiSuggestionState.failed;
    }
    _aiCancelToken = null;
    notifyListeners();
  }

  /// Volta as notas para antes da sugestão.
  void undoSuggestion() {
    final before = _ratingsBeforeAi;
    if (before != null) _ratings = before;
    _ratingsBeforeAi = null;
    _aiReason = null;
    _aiRatings.clear();
    _aiState = AiSuggestionState.idle;
    notifyListeners();
  }

  /// Valida e salva. Retorna a dívida salva, ou `null` se algum campo está
  /// inválido ([errorOf]) ou se a chamada falhou ([errorMessage]).
  Future<DebtModel?> save() async {
    if (!canSave) return null;
    _errorMessage = null;
    _errors
      ..clear()
      ..addAll(_validate());
    if (_errors.isNotEmpty) {
      notifyListeners();
      return null;
    }

    _isSaving = true;
    notifyListeners();

    DebtModel? saved;
    try {
      final debt = initial;
      saved = debt == null
          ? await _postDebt(_body)
          : await _putDebt(debt, _body);
    } catch (_) {
      _errorMessage = 'Não foi possível salvar a dívida. Tente novamente.';
    }

    if (_isDisposed) return saved;
    _isSaving = false;
    notifyListeners();
    return saved;
  }

  /// Body do POST e do PUT, como no contrato.
  Map<String, dynamic> get _body => {
    'title': titleController.text.trim(),
    'description': _textOrNull(descriptionController),
    'system': _system,
    'component': _textOrNull(componentController),
    'type': _type,
    'assignee': _assignee?.toJson(),
    'status': _status.label,
    'foundIn': _foundIn,
    'references': [
      for (final input in _references)
        if (input.text.text.trim() case final text when text.isNotEmpty) text,
    ],
    'impact': _ratings.impact,
    'risk': _ratings.risk,
    'effort': _ratings.effort,
    'score': score,
  };

  Map<String, String> _validate() => {
    if (titleController.text.trim().isEmpty) 'title': 'Informe o título.',
    if (_system == null) 'system': 'Escolha o sistema.',
    if (_type == null) 'type': 'Escolha o tipo.',
  };

  void _select(String field, VoidCallback update) {
    update();
    _errors.remove(field);
    notifyListeners();
  }

  /// Reage só quando o texto muda. O controller também avisa quando o cursor
  /// ou o foco mudam, e isso não pode apagar o erro do campo.
  void _watchText(TextEditingController controller, String field) {
    var last = controller.text;
    controller.addListener(() {
      if (controller.text == last) return;
      last = controller.text;
      _errors.remove(field);
      notifyListeners();
    });
  }

  ReferenceInput _newReference(String text, {bool autofocus = false}) {
    final controller = TextEditingController(text: text);
    _watchText(controller, 'references');
    return (
      key: ValueKey('reference-${_referenceSeed++}'),
      text: controller,
      autofocus: autofocus,
    );
  }

  static String? _textOrNull(TextEditingController controller) {
    final text = controller.text.trim();
    return text.isEmpty ? null : text;
  }

  static List<String> _withCurrent(List<String> options, String? current) =>
      current == null || options.contains(current)
      ? options
      : [...options, current];

  // Simula o POST /debts. Trocar pela chamada ao HttpClient na integração.
  Future<DebtModel> _postDebt(Map<String, dynamic> body) async {
    await Future<void>.delayed(_saveDelay);
    final now = DateTime.now().toUtc();
    return DebtModel.fromJson({
      ...body,
      'id': 'd_${now.microsecondsSinceEpoch}',
      'createdAt': now.toIso8601String(),
      'updatedAt': now.toIso8601String(),
      if (body['status'] == DebtStatus.done.label)
        'resolvedAt': now.toIso8601String(),
    });
  }

  // Simula o PUT /debts/{id}.
  Future<DebtModel> _putDebt(DebtModel debt, Map<String, dynamic> body) async {
    await Future<void>.delayed(_saveDelay);
    final now = DateTime.now().toUtc();
    final status = DebtStatus.fromLabel(body['status'] as String);
    return DebtModel.fromJson({
      ...body,
      'id': debt.id,
      'createdAt': debt.createdAt.toIso8601String(),
      'updatedAt': now.toIso8601String(),
      'resolvedAt': debt.resolvedAtAfter(status, now)?.toIso8601String(),
    });
  }

  @override
  void dispose() {
    _isDisposed = true;
    _aiCancelToken?.cancel();
    titleController.dispose();
    descriptionController.dispose();
    componentController.dispose();
    titleFocus.dispose();
    scrollController.dispose();
    for (final input in _references) {
      input.text.dispose();
    }
    super.dispose();
  }
}
