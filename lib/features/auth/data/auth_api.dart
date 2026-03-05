import 'package:dio/dio.dart';
import 'package:couples_app/core/api/endpoints.dart';
import 'package:couples_app/features/auth/domain/models/auth_response.dart';
import 'package:couples_app/features/auth/domain/models/login_request.dart';
import 'package:couples_app/features/auth/domain/models/register_request.dart';

class AuthApi {
  final Dio _dio;

  AuthApi(this._dio);

  Future<AuthResponse> register(RegisterRequest request) async {
    final response = await _dio.post(
      Endpoints.register,
      data: request.toJson(),
    );
    return AuthResponse.fromJson(response.data as Map<String, dynamic>);
  }

  Future<AuthResponse> login(LoginRequest request) async {
    final response = await _dio.post(
      Endpoints.login,
      data: request.toJson(),
    );
    return AuthResponse.fromJson(response.data as Map<String, dynamic>);
  }

  Future<AuthResponse> refreshToken(String refreshToken) async {
    final response = await _dio.post(
      Endpoints.refresh,
      data: {'refreshToken': refreshToken},
    );
    return AuthResponse.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> logout(String refreshToken) async {
    await _dio.post(
      Endpoints.logout,
      data: {'refreshToken': refreshToken},
    );
  }

  Future<void> updateFcmToken(String token) async {
    await _dio.post(
      Endpoints.fcmToken,
      data: {'token': token},
    );
  }
}
