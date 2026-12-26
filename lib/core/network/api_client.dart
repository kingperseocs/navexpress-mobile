import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';

/// Requests to the POS. No logging interceptor on purpose: it would print
/// passwords and session tokens.
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: '${AppConfig.apiBaseUrl}/api/mobile/v1',
      connectTimeout: const Duration(seconds: 8),
      sendTimeout: const Duration(seconds: 15),
      // The local POS compiles each route the first time it is asked for.
      receiveTimeout: const Duration(seconds: 40),
      contentType: Headers.jsonContentType,
    ),
  );
  ref.onDispose(dio.close);
  return dio;
});

enum ApiErrorKind {
  /// The POS could not be reached: no signal, or it is turned off.
  offline,

  /// The session is no longer valid.
  unauthorized,

  /// The POS answered that it can't be done; [ApiException.message] says why.
  rejected,

  /// The POS failed, or answered something the app doesn't understand.
  server,
}

/// A failed request, with a message ready to show.
class ApiException implements Exception {
  const ApiException(this.kind, this.message, {this.code});

  final ApiErrorKind kind;
  final String message;
  final String? code;

  static const offlineMessage =
      'No se pudo conectar con el POS. Revisa tu conexión y que el POS esté encendido.';
  static const serverMessage = 'El POS tuvo un problema. Inténtalo de nuevo.';

  @override
  String toString() => 'ApiException($kind, $code)';
}

/// Runs a request and turns any failure into an [ApiException].
Future<T> apiCall<T>(Future<T> Function() request) async {
  try {
    return await request();
  } on DioException catch (error) {
    throw _fromDio(error);
  } on TypeError {
    throw _unexpectedAnswer;
  } on ArgumentError {
    throw _unexpectedAnswer;
  }
}

const _unexpectedAnswer = ApiException(ApiErrorKind.server, ApiException.serverMessage);

ApiException _fromDio(DioException error) {
  final response = error.response;
  if (response == null) {
    return const ApiException(ApiErrorKind.offline, ApiException.offlineMessage);
  }
  final status = response.statusCode ?? 0;
  if (response.data case {'code': final String code, 'error': final String message}) {
    final kind = switch (status) {
      401 when code == 'unauthorized' => ApiErrorKind.unauthorized,
      >= 500 => ApiErrorKind.server,
      _ => ApiErrorKind.rejected,
    };
    return ApiException(kind, message, code: code);
  }
  return const ApiException(ApiErrorKind.server, ApiException.serverMessage);
}
