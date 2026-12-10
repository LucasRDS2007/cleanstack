/// Faixas de prioridade, da mais urgente para a menos urgente.
enum DebtPriority {
  critical('Crítica', 80, 100),
  high('Alta', 60, 79),
  medium('Média', 40, 59),
  low('Baixa', 20, 39),
  minimal('Mínima', 0, 19);

  const DebtPriority(this.label, this.minScore, this.maxScore);

  final String label;
  final int minScore;
  final int maxScore;

  static DebtPriority fromScore(int score) => values.firstWhere(
    (priority) => score >= priority.minScore,
    orElse: () => minimal,
  );
}

enum DebtStatus {
  todo('A fazer'),
  inProgress('Em andamento'),
  done('Concluída');

  const DebtStatus(this.label);

  /// Texto exibido no app e trocado com a API.
  final String label;

  static DebtStatus fromLabel(String label) =>
      values.firstWhere((status) => status.label == label);
}

/// Grupos da lista: concluídas primeiro, depois as faixas de prioridade.
/// Uma dívida concluída sai da faixa dela e entra em [done].
enum DebtGroup {
  done(null),
  critical(DebtPriority.critical),
  high(DebtPriority.high),
  medium(DebtPriority.medium),
  low(DebtPriority.low),
  minimal(DebtPriority.minimal);

  const DebtGroup(this.priority);

  /// Faixa do grupo, ou `null` em [done].
  final DebtPriority? priority;

  String get label => priority?.label ?? 'Concluídas';

  static DebtGroup of(DebtModel debt) => debt.status == DebtStatus.done
      ? done
      : values.firstWhere((group) => group.priority == debt.priority);
}

/// Campos que podem ser filtrados, na ordem em que aparecem no dialog.
enum DebtFilterField {
  status('Status'),
  assignee('Responsável'),
  role('Cargo'),
  system('Sistema'),
  type('Tipo');

  const DebtFilterField(this.label);

  final String label;

  /// Opção em que a dívida se encaixa, ou `null` se não houver nenhuma.
  String? valueOf(DebtModel debt) => switch (this) {
    status => debt.status.label,
    assignee => debt.assignee?.name ?? 'Sem responsável',
    role => debt.assignee?.role,
    system => debt.system,
    type => debt.type,
  };
}

/// Opção marcada no filtro.
typedef DebtFilterOption = (DebtFilterField field, String value);

/// Pessoa responsável pela dívida.
class DebtAssignee {
  const DebtAssignee({required this.name, required this.role});

  factory DebtAssignee.fromJson(Map<String, dynamic> json) => DebtAssignee(
    name: json['name'] as String,
    role: json['role'] as String? ?? '',
  );

  final String name;
  final String role;

  Map<String, dynamic> toJson() => {'name': name, 'role': role};
}

class DebtModel {
  const DebtModel({
    required this.id,
    required this.title,
    required this.system,
    required this.type,
    required this.status,
    required this.impact,
    required this.risk,
    required this.effort,
    required this.score,
    required this.createdAt,
    required this.updatedAt,
    this.resolvedAt,
    this.description,
    this.component,
    this.assignee,
    this.foundIn,
    this.references = const [],
  });

  factory DebtModel.fromJson(Map<String, dynamic> json) => DebtModel(
    id: json['id'] as String,
    title: json['title'] as String,
    description: json['description'] as String?,
    system: json['system'] as String,
    component: json['component'] as String?,
    type: json['type'] as String,
    // O backend pode mandar o objeto com o nome vazio no lugar de null.
    assignee: switch (json['assignee']) {
      {'name': final String name} when name.trim().isNotEmpty =>
        DebtAssignee.fromJson(json['assignee'] as Map<String, dynamic>),
      _ => null,
    },
    status: DebtStatus.fromLabel(json['status'] as String),
    foundIn: json['foundIn'] as String?,
    references: [...?(json['references'] as List?)?.cast<String>()],
    impact: json['impact'] as int,
    risk: json['risk'] as int,
    effort: json['effort'] as int,
    score: json['score'] as int,
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: DateTime.parse(json['updatedAt'] as String),
    resolvedAt: switch (json['resolvedAt']) {
      final String date => DateTime.parse(date),
      _ => null,
    },
  );

  final String id;
  final String title;
  final String? description;
  final String system;
  final String? component;
  final String type;
  final DebtAssignee? assignee;
  final DebtStatus status;

  /// Origem da dívida. Não é obrigatória no POST, por isso pode vir nula.
  final String? foundIn;

  /// Links de apoio. Lista vazia quando não houver nenhum.
  final List<String> references;
  final int impact;
  final int risk;
  final int effort;

  /// Pontuação de 1 a 100, calculada pelo app ao salvar.
  final int score;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Quando a dívida foi concluída. Definido pelo backend: preenchido ao
  /// entrar em Concluída e `null` fora dela. Não vai no body do POST e do PUT.
  /// A API atual ainda não manda; sem ele, o Painel usa o `updatedAt`.
  final DateTime? resolvedAt;

  DebtModel copyWith({
    DebtStatus? status,
    DateTime? updatedAt,
    DateTime? Function()? resolvedAt,
  }) => DebtModel(
    id: id,
    title: title,
    description: description,
    system: system,
    component: component,
    type: type,
    assignee: assignee,
    status: status ?? this.status,
    foundIn: foundIn,
    references: references,
    impact: impact,
    risk: risk,
    effort: effort,
    score: score,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    resolvedAt: resolvedAt == null ? this.resolvedAt : resolvedAt(),
  );

  DebtPriority get priority => DebtPriority.fromScore(score);

  bool get isOpen => status != DebtStatus.done;

  /// O `resolvedAt` depois de ir para [next], seguindo a regra do backend:
  /// ao entrar em Concluída vira [now], ao sair volta a `null`, e quem já
  /// estava concluída mantém a data. Usado pelos mocks.
  DateTime? resolvedAtAfter(DebtStatus next, DateTime now) {
    if (next != DebtStatus.done) return null;
    return status == DebtStatus.done ? resolvedAt : now;
  }

  /// Score de 1 a 100 a partir das notas de 1 a 5. Impacto e risco altos
  /// aumentam a prioridade, e esforço baixo também. A fórmula chega a 0 com
  /// 1/1/5; o piso de 1 deixa claro que toda dívida registrada pesa algo.
  static int scoreOf({
    required int impact,
    required int risk,
    required int effort,
  }) => (((impact + risk) * 2 + (6 - effort) - 5) * 5).clamp(1, 100);

  /// Endereço de uma referência, ou `null` se ela não for um link http(s).
  static Uri? linkFrom(String reference) {
    final uri = Uri.tryParse(reference.trim());
    if (uri == null || uri.host.isEmpty) return null;
    return uri.isScheme('https') || uri.isScheme('http') ? uri : null;
  }
}
