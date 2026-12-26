import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../domain/app_user.dart';

final authApiProvider = Provider<AuthApi>((ref) => AuthApi(ref.watch(dioProvider)));

class AuthApi {
  const AuthApi(this._dio);

  final Dio _dio;

  Future<Session> login(String username, String password) => apiCall(() async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/auth/login',
      data: {'username': username, 'password': password},
    );
    return Session.fromJson(response.data!);
  });

  Future<AppUser> me(String token) => apiCall(() async {
    final response = await _dio.get<Map<String, dynamic>>('/auth/me', options: _bearer(token));
    return AppUser.fromJson(response.data!['user'] as Map<String, dynamic>);
  });

  Future<void> logout(String token) =>
      apiCall(() => _dio.post<void>('/auth/logout', options: _bearer(token)));

  Options _bearer(String token) => Options(headers: {'Authorization': 'Bearer $token'});
}
