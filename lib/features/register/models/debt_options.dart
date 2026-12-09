import 'package:cleanstack/features/backlog/models/debt_model.dart';

/// Opções dos selects do formulário. O contrato define que elas ficam fixas
/// no app.
abstract final class DebtOptions {
  static const List<String> systems = [
    'API de Pagamentos',
    'Checkout',
    'Portal do Cliente',
    'Relatórios',
  ];

  static const List<String> types = [
    'Código',
    'Dependência',
    'Desempenho',
    'Documentação',
    'Observabilidade',
    'Segurança',
    'Testes',
  ];

  static const List<DebtAssignee> assignees = [
    DebtAssignee(name: 'Ana Souza', role: 'Backend'),
    DebtAssignee(name: 'Bruno Lima', role: 'Tech Lead'),
    DebtAssignee(name: 'Carla Dias', role: 'Full Stack'),
  ];

  static const List<String> foundIn = [
    'Auditoria',
    'Code review',
    'Código',
    'Monitoramento',
    'Suporte',
    'Ticket',
    'TODO no código',
  ];
}
