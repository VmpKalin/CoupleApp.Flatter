import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:couples_app/core/api/api_client.dart';
import 'package:couples_app/features/auth/data/auth_api.dart';
import 'package:couples_app/features/auth/data/auth_local_storage.dart';
import 'package:couples_app/features/auth/domain/models/login_request.dart';
import 'package:couples_app/features/auth/domain/models/register_request.dart';
import 'package:couples_app/features/auth/domain/models/user_model.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthState {
  final AuthStatus status;
  final UserModel? user;
  final String? errorMessage;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.errorMessage,
  });

  AuthState copyWith({
    AuthStatus? status,
    UserModel? user,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage,
    );
  }

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isLoading => status == AuthStatus.loading;
  bool get isPaired => user?.coupleId != null;
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthApi _authApi;
  final AuthLocalStorage _storage;

  AuthNotifier({
    required AuthApi authApi,
    required AuthLocalStorage storage,
  })  : _authApi = authApi,
        _storage = storage,
        super(const AuthState()) {
    checkAuth();
  }

  Future<void> checkAuth() async {
    state = state.copyWith(status: AuthStatus.loading);

    final accessToken = await _storage.getAccessToken();
    final user = await _storage.getUser();

    if (accessToken != null && user != null) {
      state = AuthState(
        status: AuthStatus.authenticated,
        user: user,
      );
    } else {
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);

    try {
      final response = await _authApi.login(
        LoginRequest(email: email, password: password),
      );

      await _storage.saveTokens(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
      );
      await _storage.saveUser(response.user);

      state = AuthState(
        status: AuthStatus.authenticated,
        user: response.user,
      );
    } on DioException catch (e) {
      final message = _extractErrorMessage(e);
      state = AuthState(
        status: AuthStatus.error,
        errorMessage: message,
      );
    } catch (e) {
      state = AuthState(
        status: AuthStatus.error,
        errorMessage: 'Невідома помилка. Спробуйте пізніше.',
      );
    }
  }

  Future<void> register(String email, String password, String displayName) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);

    try {
      final response = await _authApi.register(
        RegisterRequest(
          email: email,
          password: password,
          displayName: displayName,
        ),
      );

      await _storage.saveTokens(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
      );
      await _storage.saveUser(response.user);

      state = AuthState(
        status: AuthStatus.authenticated,
        user: response.user,
      );
    } on DioException catch (e) {
      final message = _extractErrorMessage(e);
      state = AuthState(
        status: AuthStatus.error,
        errorMessage: message,
      );
    } catch (e) {
      state = AuthState(
        status: AuthStatus.error,
        errorMessage: 'Невідома помилка. Спробуйте пізніше.',
      );
    }
  }

  Future<void> refreshToken() async {
    final currentRefreshToken = await _storage.getRefreshToken();
    if (currentRefreshToken == null) {
      await logout();
      return;
    }

    try {
      final response = await _authApi.refreshToken(currentRefreshToken);

      await _storage.saveTokens(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
      );
      await _storage.saveUser(response.user);

      state = AuthState(
        status: AuthStatus.authenticated,
        user: response.user,
      );
    } catch (_) {
      await logout();
    }
  }

  Future<void> logout() async {
    try {
      final refreshToken = await _storage.getRefreshToken();
      if (refreshToken != null) {
        await _authApi.logout(refreshToken);
      }
    } catch (_) {
      // Ignore API errors during logout
    } finally {
      await _storage.clear();
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  void updateUser(UserModel user) {
    _storage.saveUser(user);
    state = state.copyWith(user: user);
  }

  String _extractErrorMessage(DioException e) {
    final data = e.response?.data;
    if (data is Map<String, dynamic> && data.containsKey('message')) {
      return data['message'] as String;
    }
    switch (e.response?.statusCode) {
      case 400:
        return 'Невірні дані. Перевірте введену інформацію.';
      case 401:
        return 'Невірний email або пароль.';
      case 409:
        return 'Користувач з таким email вже існує.';
      case 500:
        return 'Помилка сервера. Спробуйте пізніше.';
      default:
        return 'Помилка з\'єднання. Перевірте інтернет.';
    }
  }
}

final authApiProvider = Provider<AuthApi>((ref) {
  final dio = ref.watch(dioProvider);
  return AuthApi(dio);
});

final authLocalStorageProvider = Provider<AuthLocalStorage>((ref) {
  final storage = ref.watch(flutterSecureStorageProvider);
  return AuthLocalStorage(storage: storage);
});

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final authApi = ref.watch(authApiProvider);
  final storage = ref.watch(authLocalStorageProvider);
  return AuthNotifier(authApi: authApi, storage: storage);
});
