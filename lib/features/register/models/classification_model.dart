/// Sugestão de classificação devolvida pela IA.
class ClassificationModel {
  const ClassificationModel({
    required this.impact,
    required this.risk,
    required this.effort,
    required this.reason,
  });

  /// Lê o JSON pedido no system instruction:
  /// `{"impacto": n, "risco": n, "esforco": n, "justificativa": "..."}`.
  /// Lança [FormatException] se faltar campo ou se uma nota sair de 1 a 5.
  factory ClassificationModel.fromJson(Map<String, dynamic> json) =>
      ClassificationModel(
        impact: _rating(json, 'impacto'),
        risk: _rating(json, 'risco'),
        effort: _rating(json, 'esforco'),
        reason: switch (json['justificativa']) {
          final String text when text.trim().isNotEmpty => text.trim(),
          _ => throw const FormatException('Sem justificativa.'),
        },
      );

  final int impact;
  final int risk;
  final int effort;

  /// Frase curta explicando as notas.
  final String reason;

  static int _rating(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is num && value == value.roundToDouble()) {
      final rating = value.toInt();
      if (rating >= 1 && rating <= 5) return rating;
    }
    throw FormatException('Nota inválida em "$key": $value');
  }
}
