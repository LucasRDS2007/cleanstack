import 'package:cleanstack/features/backlog/models/debt_mock.dart';
import 'package:cleanstack/features/backlog/models/debt_model.dart';
import 'package:cleanstack/shared/network/http_client.dart';
import 'package:flutter/foundation.dart';

/// Rotas de dívidas do contrato: listar, cadastrar, editar e mudar status.
///
/// [ApiDebtService] fala com o backend; [MockDebtService] responde com os
/// dados de `debt_mock.dart`; [FallbackDebtService] tenta a API e cai no mock
/// se ela falhar. Trocar entre eles é só mudar [current].
abstract interface class DebtService {
  /// Implementação usada pelos controllers. Uma instância só, para a Lista e
  /// o formulário saberem de qual fonte veio a lista carregada.
  static DebtService current = FallbackDebtService();

  /// Todas as dívidas, incluindo as concluídas, por score decrescente.
  Future<List<DebtModel>> list();

  /// Cadastra a dívida com o [body] do formulário (POST).
  Future<DebtModel> create(Map<String, dynamic> body);

  /// Substitui todos os campos de [debt] pelo [body] do formulário (PUT).
  Future<DebtModel> update(DebtModel debt, Map<String, dynamic> body);

  /// Muda só o status (PATCH).
  Future<DebtModel> updateStatus(DebtModel debt, DebtStatus status);
}

class ApiDebtService implements DebtService {
  ApiDebtService({HttpClient? httpClient}) : _http = httpClient ?? HttpClient();

  final HttpClient _http;

  @override
  Future<List<DebtModel>> list() async {
    final data = await _http.getList('/debts');
    final debts = <DebtModel>[];
    for (final item in data) {
      // Um item fora do contrato fica de fora, em vez de derrubar a lista.
      try {
        debts.add(DebtModel.fromJson(item as Map<String, dynamic>));
      } catch (error) {
        debugPrint('Dívida ignorada, fora do contrato ($error): $item');
      }
    }
    return debts;
  }

  @override
  Future<DebtModel> create(Map<String, dynamic> body) async =>
      DebtModel.fromJson(await _http.post('/debts', data: body));

  @override
  Future<DebtModel> update(DebtModel debt, Map<String, dynamic> body) async =>
      DebtModel.fromJson(await _http.put('/debts/${debt.id}', data: body));

  @override
  Future<DebtModel> updateStatus(DebtModel debt, DebtStatus status) async =>
      DebtModel.fromJson(
        await _http.patch(
          '/debts/${debt.id}/status',
          data: {'status': status.label},
        ),
      );
}

/// API com reserva: cada [list] tenta o backend e, se ele falhar, carrega o
/// mock. Cadastro, edição e status seguem a fonte da última lista, sem cair
/// no mock por conta própria: um POST que falhou não pode parecer salvo.
class FallbackDebtService implements DebtService {
  FallbackDebtService({DebtService? api, DebtService? mock})
    : _api = api ?? ApiDebtService(),
      // Sem a espera longa: a API que falhou já fez a pessoa esperar.
      _mock = mock ?? MockDebtService(listDelay: Duration.zero);

  final DebtService _api;
  final DebtService _mock;
  late DebtService _source = _api;

  /// Se a lista atual veio do mock.
  bool get isUsingMock => identical(_source, _mock);

  @override
  Future<List<DebtModel>> list() async {
    try {
      final debts = await _api.list();
      _source = _api;
      return debts;
    } catch (error) {
      debugPrint('API indisponível, usando os dados de exemplo: $error');
      _source = _mock;
      return _mock.list();
    }
  }

  @override
  Future<DebtModel> create(Map<String, dynamic> body) => _source.create(body);

  @override
  Future<DebtModel> update(DebtModel debt, Map<String, dynamic> body) =>
      _source.update(debt, body);

  @override
  Future<DebtModel> updateStatus(DebtModel debt, DebtStatus status) =>
      _source.updateStatus(debt, status);
}

/// Backend simulado em memória, com esperas para ver os carregamentos. As
/// mudanças duram enquanto o app estiver aberto.
class MockDebtService implements DebtService {
  /// [listDelay] é longa por padrão, para ver o skeleton da lista.
  MockDebtService({this.listDelay = const Duration(seconds: 3)});

  final Duration listDelay;
  static const Duration _saveDelay = Duration(milliseconds: 900);
  static const Duration _statusDelay = Duration(milliseconds: 600);

  /// Compartilhado entre instâncias: a Lista e o formulário criam as suas.
  static List<DebtModel>? _store;

  List<DebtModel> get _debts =>
      _store ??= debtMock.map(DebtModel.fromJson).toList();

  @override
  Future<List<DebtModel>> list() async {
    await Future<void>.delayed(listDelay);
    return [..._debts]..sort((a, b) => b.score.compareTo(a.score));
  }

  @override
  Future<DebtModel> create(Map<String, dynamic> body) async {
    await Future<void>.delayed(_saveDelay);
    final now = DateTime.now().toUtc();
    final debt = DebtModel.fromJson({
      ...body,
      'id': 'd_${now.microsecondsSinceEpoch}',
      'createdAt': now.toIso8601String(),
      'updatedAt': now.toIso8601String(),
      if (body['status'] == DebtStatus.done.label)
        'resolvedAt': now.toIso8601String(),
    });
    _store = [..._debts, debt];
    return debt;
  }

  @override
  Future<DebtModel> update(DebtModel debt, Map<String, dynamic> body) async {
    await Future<void>.delayed(_saveDelay);
    final now = DateTime.now().toUtc();
    final status = DebtStatus.fromLabel(body['status'] as String);
    return _replace(
      DebtModel.fromJson({
        ...body,
        'id': debt.id,
        'createdAt': debt.createdAt.toIso8601String(),
        'updatedAt': now.toIso8601String(),
        'resolvedAt': debt.resolvedAtAfter(status, now)?.toIso8601String(),
      }),
    );
  }

  @override
  Future<DebtModel> updateStatus(DebtModel debt, DebtStatus status) async {
    await Future<void>.delayed(_statusDelay);
    final now = DateTime.now().toUtc();
    return _replace(
      debt.copyWith(
        status: status,
        updatedAt: now,
        resolvedAt: () => debt.resolvedAtAfter(status, now),
      ),
    );
  }

  DebtModel _replace(DebtModel debt) {
    _store = [for (final item in _debts) item.id == debt.id ? debt : item];
    return debt;
  }
}
