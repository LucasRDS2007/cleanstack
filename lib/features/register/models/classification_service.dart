import 'dart:convert';

import 'package:cleanstack/features/register/models/classification_model.dart';
import 'package:cleanstack/shared/network/http_client.dart';
import 'package:cleanstack/shared/network/http_client_exception.dart';
import 'package:dio/dio.dart';

/// Erro da classificação. [reason] é o motivo técnico, só para log: a tela
/// mostra sempre a mesma mensagem.
class ClassificationException implements Exception {
  const ClassificationException(this.reason);

  final String reason;

  @override
  String toString() => 'ClassificationException: $reason';
}

/// Pede ao Gemini as notas de impacto, risco e esforço de uma dívida. Envia
/// um JSON com os dados da dívida e recebe um JSON com as notas.
class ClassificationService {
  ClassificationService({HttpClient? httpClient})
    : _httpClient = httpClient ?? HttpClient();

  /// Vem do .env, fora do git. Rode com `--dart-define-from-file=.env`.
  /// Mesmo assim, a chave vai embutida no app: na produção, o ideal é o
  /// backend chamar o Gemini.
  static const String _apiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const String _model = 'gemini-3.1-flash-lite';
  static const String _url =
      'https://generativelanguage.googleapis.com/v1beta/models/'
      '$_model:generateContent';

  static const String _systemInstruction =
      'Você classifica dívidas técnicas de software.\n'
      'Com base nos dados abaixo, dê notas de 1 a 5:\n'
      '- impacto: quanto atrapalha usuários e a equipe\n'
      '- risco: chance de causar falha ou incidente\n'
      '- esforco: trabalho para resolver (1 = horas, 5 = semanas)\n'
      'Considere o tipo e o sistema, eles pesam nas notas.\n'
      'Responda APENAS e exclusivamente em JSON:\n'
      '{"impacto": n, "risco": n, "esforco": n, '
      '"justificativa": "uma frase curta"}';

  /// Força a resposta no formato do system instruction.
  static const Map<String, dynamic> _responseSchema = {
    'type': 'OBJECT',
    'properties': {
      'impacto': {'type': 'INTEGER', 'minimum': 1, 'maximum': 5},
      'risco': {'type': 'INTEGER', 'minimum': 1, 'maximum': 5},
      'esforco': {'type': 'INTEGER', 'minimum': 1, 'maximum': 5},
      'justificativa': {'type': 'STRING'},
    },
    'required': ['impacto', 'risco', 'esforco', 'justificativa'],
    'propertyOrdering': ['impacto', 'risco', 'esforco', 'justificativa'],
  };

  final HttpClient _httpClient;

  /// Classifica a dívida. Título e descrição são obrigatórios; os outros
  /// campos, se vazios, não são enviados.
  /// Lança [ClassificationException] com a mensagem para a tela.
  Future<ClassificationModel> classify({
    required String title,
    required String description,
    String? system,
    String? component,
    String? type,
    CancelToken? cancelToken,
  }) async {
    if (_apiKey.isEmpty) {
      throw const ClassificationException(
        'A chave da IA não está configurada. Rode o app com '
        '--dart-define-from-file=.env.',
      );
    }
    final titulo = _textOrNull(title);
    final descricao = _textOrNull(description);
    if (titulo == null || descricao == null) {
      throw const ClassificationException(
        'Preencha o título e a descrição para pedir uma sugestão.',
      );
    }

    final input = {
      'titulo': titulo,
      'descricao': descricao,
      'sistema': ?_textOrNull(system),
      'componente': ?_textOrNull(component),
      'tipo': ?_textOrNull(type),
    };

    final Map<String, dynamic> response;
    try {
      response = await _httpClient.post(
        _url,
        headers: {'x-goog-api-key': _apiKey},
        cancelToken: cancelToken,
        data: {
          'systemInstruction': {
            'parts': [
              {'text': _systemInstruction},
            ],
          },
          'contents': [
            {
              'role': 'user',
              'parts': [
                {'text': jsonEncode(input)},
              ],
            },
          ],
          'generationConfig': {
            'responseMimeType': 'application/json',
            'responseSchema': _responseSchema,
          },
        },
      );
    } on HttpClientException catch (error) {
      throw ClassificationException(_messageFor(error));
    } on TypeError {
      // O HttpClient espera um objeto JSON na resposta.
      throw const ClassificationException(_unexpectedFormat);
    }

    return _parse(response);
  }

  static const String _unexpectedFormat =
      'A IA respondeu num formato inesperado. Tente de novo.';

  /// Tira o JSON de dentro da resposta do Gemini.
  ClassificationModel _parse(Map<String, dynamic> response) {
    final text = switch (response) {
      {
        'candidates': [{'content': {'parts': final List<dynamic> parts}}, ...],
      } =>
        parts
            .whereType<Map<String, dynamic>>()
            .where((part) => part['thought'] != true)
            .map((part) => part['text'])
            .whereType<String>()
            .join(),
      _ => '',
    };

    if (text.trim().isEmpty) {
      // Sem texto: conteúdo bloqueado ou resposta cortada.
      throw const ClassificationException(
        'A IA não conseguiu classificar esta dívida. Revise o texto ou '
        'classifique manualmente.',
      );
    }

    try {
      return ClassificationModel.fromJson(
        jsonDecode(_stripCodeFence(text)) as Map<String, dynamic>,
      );
    } on FormatException {
      throw const ClassificationException(_unexpectedFormat);
    } on TypeError {
      throw const ClassificationException(_unexpectedFormat);
    }
  }

  static String _messageFor(HttpClientException error) =>
      switch (error.statusCode) {
        null => error.message,
        400 => 'A IA recusou o pedido. Revise os dados e tente de novo.',
        401 || 403 => 'A chave da IA é inválida ou não tem permissão.',
        404 => 'O modelo da IA não foi encontrado.',
        429 => 'O limite de uso da IA foi atingido. Tente mais tarde.',
        >= 500 => 'A IA está indisponível agora. Tente de novo em instantes.',
        _ => 'Não foi possível falar com a IA. Tente de novo.',
      };

  /// Remove um bloco ```json ... ```, caso o modelo o use mesmo assim.
  static String _stripCodeFence(String text) {
    final match = RegExp(
      r'^\s*```(?:json)?\s*([\s\S]*?)\s*```\s*$',
    ).firstMatch(text);
    return match?.group(1) ?? text;
  }

  static String? _textOrNull(String? value) {
    final text = value?.trim();
    return text == null || text.isEmpty ? null : text;
  }
}
