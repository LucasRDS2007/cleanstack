import 'dart:convert';

import 'package:cleanstack/features/register/models/classification_model.dart';
import 'package:cleanstack/shared/network/http_client.dart';
import 'package:cleanstack/shared/network/http_client_exception.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Erro da classificação. [reason] é o motivo técnico, só para log: a tela
/// mostra sempre a mesma mensagem.
class ClassificationException implements Exception {
  const ClassificationException(this.reason);

  final String reason;

  @override
  String toString() => 'ClassificationException: $reason';
}

/// Pede a uma IA as notas de impacto, risco e esforço de uma dívida. Envia
/// um JSON com os dados da dívida e recebe um JSON com as notas.
///
/// Usa a Groq primeiro. Se ela falhar por qualquer motivo, tenta o Gemini.
/// As chaves vêm do .env, carregado no `Initializer`. O arquivo fica fora do
/// git, mas vai junto no app: na produção, o ideal é o backend chamar a IA.
class ClassificationService {
  ClassificationService({HttpClient? httpClient})
    : _httpClient = httpClient ?? HttpClient();

  // Groq (primária): API no formato da OpenAI.
  static String get _groqKey => dotenv.maybeGet('GROQ_API_KEY') ?? '';
  static const String _groqModel = 'openai/gpt-oss-20b';
  static const String _groqUrl =
      'https://api.groq.com/openai/v1/chat/completions';

  // Gemini (reserva).
  static String get _geminiKey => dotenv.maybeGet('GEMINI_API_KEY') ?? '';
  static const String _geminiModel = 'gemini-3.1-flash-lite';
  static const String _geminiUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/'
      '$_geminiModel:generateContent';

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

  static const List<String> _fields = [
    'impacto',
    'risco',
    'esforco',
    'justificativa',
  ];

  /// Formato da resposta no padrão JSON Schema (Groq, modo strict).
  static const Map<String, dynamic> _groqSchema = {
    'type': 'object',
    'properties': {
      'impacto': {'type': 'integer', 'minimum': 1, 'maximum': 5},
      'risco': {'type': 'integer', 'minimum': 1, 'maximum': 5},
      'esforco': {'type': 'integer', 'minimum': 1, 'maximum': 5},
      'justificativa': {'type': 'string'},
    },
    'required': _fields,
    'additionalProperties': false,
  };

  /// Mesmo formato no padrão do Gemini.
  static const Map<String, dynamic> _geminiSchema = {
    'type': 'OBJECT',
    'properties': {
      'impacto': {'type': 'INTEGER', 'minimum': 1, 'maximum': 5},
      'risco': {'type': 'INTEGER', 'minimum': 1, 'maximum': 5},
      'esforco': {'type': 'INTEGER', 'minimum': 1, 'maximum': 5},
      'justificativa': {'type': 'STRING'},
    },
    'required': _fields,
    'propertyOrdering': _fields,
  };

  static const String _unexpectedFormat = 'Resposta em formato inesperado.';

  final HttpClient _httpClient;

  /// Classifica a dívida. Título e descrição são obrigatórios; os outros
  /// campos, se vazios, não são enviados. Lança [ClassificationException]
  /// só se as duas IAs falharem.
  Future<ClassificationModel> classify({
    required String title,
    required String description,
    String? system,
    String? component,
    String? type,
    CancelToken? cancelToken,
  }) async {
    final titulo = _textOrNull(title);
    final descricao = _textOrNull(description);
    if (titulo == null || descricao == null) {
      throw const ClassificationException(
        'Preencha o título e a descrição para pedir uma sugestão.',
      );
    }

    final input = jsonEncode({
      'titulo': titulo,
      'descricao': descricao,
      'sistema': ?_textOrNull(system),
      'componente': ?_textOrNull(component),
      'tipo': ?_textOrNull(type),
    });

    final ClassificationException groqError;
    try {
      return await _classifyWithGroq(input, cancelToken);
    } on ClassificationException catch (error) {
      if (cancelToken?.isCancelled ?? false) rethrow;
      groqError = error;
      debugPrint('Groq falhou, tentando o Gemini: ${error.reason}');
    }

    try {
      return await _classifyWithGemini(input, cancelToken);
    } on ClassificationException catch (error) {
      throw ClassificationException(
        'Groq: ${groqError.reason} | Gemini: ${error.reason}',
      );
    }
  }

  Future<ClassificationModel> _classifyWithGroq(
    String input,
    CancelToken? cancelToken,
  ) async {
    if (_groqKey.isEmpty) {
      throw const ClassificationException('GROQ_API_KEY não está no .env.');
    }
    final response = await _post(
      _groqUrl,
      headers: {'Authorization': 'Bearer $_groqKey'},
      cancelToken: cancelToken,
      data: {
        'model': _groqModel,
        'messages': [
          {'role': 'system', 'content': _systemInstruction},
          {'role': 'user', 'content': input},
        ],
        'temperature': 0.2,
        // O gpt-oss raciocina antes de responder. Pouco basta para 3 notas.
        'reasoning_effort': 'low',
        'response_format': {
          'type': 'json_schema',
          'json_schema': {
            'name': 'classificacao',
            'strict': true,
            'schema': _groqSchema,
          },
        },
      },
    );

    final text = switch (response) {
      {'choices': [{'message': {'content': final String content}}, ...]} =>
        content,
      _ => '',
    };
    return _parseJson(text);
  }

  Future<ClassificationModel> _classifyWithGemini(
    String input,
    CancelToken? cancelToken,
  ) async {
    if (_geminiKey.isEmpty) {
      throw const ClassificationException('GEMINI_API_KEY não está no .env.');
    }
    final response = await _post(
      _geminiUrl,
      headers: {'x-goog-api-key': _geminiKey},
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
              {'text': input},
            ],
          },
        ],
        'generationConfig': {
          'responseMimeType': 'application/json',
          'responseSchema': _geminiSchema,
        },
      },
    );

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
    return _parseJson(text);
  }

  /// POST que converte qualquer falha de rede em [ClassificationException].
  Future<Map<String, dynamic>> _post(
    String url, {
    required Map<String, dynamic> headers,
    required Map<String, dynamic> data,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _httpClient.post(
        url,
        headers: headers,
        data: data,
        cancelToken: cancelToken,
      );
    } on HttpClientException catch (error) {
      throw ClassificationException(
        '${_reasonFor(error)} (status ${error.statusCode})',
      );
    } on TypeError {
      // O HttpClient espera um objeto JSON na resposta.
      throw const ClassificationException(_unexpectedFormat);
    }
  }

  /// Lê o JSON pedido no system instruction.
  ClassificationModel _parseJson(String text) {
    if (text.trim().isEmpty) {
      // Sem texto: conteúdo bloqueado ou resposta cortada.
      throw const ClassificationException('Resposta vazia.');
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

  static String _reasonFor(HttpClientException error) =>
      switch (error.statusCode) {
        null => error.message,
        400 => 'Pedido recusado.',
        401 || 403 => 'Chave inválida ou sem permissão.',
        404 => 'Modelo não encontrado.',
        429 => 'Limite de uso atingido.',
        >= 500 => 'Serviço indisponível.',
        _ => 'Falha na requisição.',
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
