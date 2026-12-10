import 'package:cleanstack/shared/network/http_client_exception.dart';
import 'package:dio/dio.dart';

class HttpClient {
  HttpClient({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: baseUrl,
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 15),
              sendTimeout: const Duration(seconds: 15),
              headers: const {'accept': 'application/json'},
            ),
          );

  /// API do Cleanstack. Caminhos relativos (`/debts`) partem daqui; URLs
  /// completas, como as da IA, ignoram este valor.
  static const String baseUrl = 'https://d2drp4qlne7zkj.cloudfront.net/api/v1';

  final Dio _dio;

  /// GET de uma rota que responde com uma lista, como `GET /debts`.
  Future<List<dynamic>> getList(
    String path, {
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) {
    return _request(
      () => _dio.get<Object?>(
        path,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
      ),
    );
  }

  Future<Map<String, dynamic>> get(
    String path, {
    String? token,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
  }) {
    return _request(
      () => _dio.get<Object?>(
        path,
        queryParameters: queryParameters,
        options: Options(
          headers: {
            ...?headers,
            if (token != null && token.trim().isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        ),
        cancelToken: cancelToken,
      ),
    );
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    String? token,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
  }) {
    return _request(
      () => _dio.post<Object?>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: Options(
          contentType: Headers.jsonContentType,
          headers: {
            ...?headers,
            if (token != null && token.trim().isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        ),
        cancelToken: cancelToken,
      ),
    );
  }

  Future<Map<String, dynamic>> put(
    String path, {
    Object? data,
    String? token,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
  }) {
    return _request(
      () => _dio.put<Object?>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: Options(
          contentType: data == null ? null : Headers.jsonContentType,
          headers: {
            ...?headers,
            if (token != null && token.trim().isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        ),
        cancelToken: cancelToken,
      ),
    );
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    Object? data,
    String? token,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
  }) {
    return _request(
      () => _dio.patch<Object?>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: Options(
          contentType: data == null ? null : Headers.jsonContentType,
          headers: {
            ...?headers,
            if (token != null && token.trim().isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        ),
        cancelToken: cancelToken,
      ),
    );
  }

  Future<Map<String, dynamic>> delete(
    String path, {
    Object? data,
    String? token,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
  }) {
    return _request(
      () => _dio.delete<Object?>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: Options(
          headers: {
            ...?headers,
            if (token != null && token.trim().isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        ),
        cancelToken: cancelToken,
      ),
    );
  }

  /// Faz a chamada e devolve o corpo no formato [T] esperado. Um corpo em
  /// outro formato vira [HttpClientException], como os erros de rede.
  Future<T> _request<T>(Future<Response<Object?>> Function() call) async {
    try {
      final response = await call();
      final data = response.data;
      if (data is T) return data;
      throw HttpClientException(
        message: 'Resposta inesperada do servidor.',
        statusCode: response.statusCode,
        responseData: data,
      );
    } on DioException catch (error) {
      throw HttpClientException(
        message: _messageFor(error),
        statusCode: error.response?.statusCode,
        responseData: error.response?.data,
      );
    }
  }

  String _messageFor(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Tempo de conexão esgotado. Tente novamente.';
      case DioExceptionType.connectionError:
        return 'Sem conexão com o servidor.';
      case DioExceptionType.cancel:
        return 'Requisição cancelada.';
      default:
        return error.message ?? 'Falha ao comunicar com o servidor.';
    }
  }
}
