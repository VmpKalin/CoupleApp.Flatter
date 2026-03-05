import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:couples_app/core/api/api_client.dart';
import 'package:couples_app/core/api/endpoints.dart';

// ─── User Model ───

class UserModel extends Equatable {
  final String id;
  final String email;
  final String displayName;
  final String? avatarUrl;
  final String? coupleId;
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.email,
    required this.displayName,
    this.avatarUrl,
    this.coupleId,
    required this.createdAt,
  });

  bool get hasPair => coupleId != null && coupleId!.isNotEmpty;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      displayName: json['displayName'] as String,
      avatarUrl: json['avatarUrl'] as String?,
      coupleId: json['coupleId'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'displayName': displayName,
      'avatarUrl': avatarUrl,
      'coupleId': coupleId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? displayName,
    String? avatarUrl,
    String? coupleId,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      coupleId: coupleId ?? this.coupleId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, email, displayName, avatarUrl, coupleId, createdAt];
}

// ─── Auth State ───

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthState extends Equatable {
  final AuthStatus status;
  final UserModel? user;
  final String? errorMessage;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.errorMessage,
  });

  const AuthState.initial() : this(status: AuthStatus.initial);

  const AuthState.loading() : this(status: AuthStatus.loading);

  const AuthState.authenticated(UserModel user)
      : this(status: AuthStatus.authenticated, user: user);

  const AuthState.unauthenticated() : this(status: AuthStatus.unauthenticated);

  const AuthState.error(String message)
      : this(status: AuthStatus.error, errorMessage: message);

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isLoading => status == AuthStatus.loading;
  bool get hasPair => user?.hasPair ?? false;

  AuthState copyWith({
    AuthStatus? status,
    UserModel? user,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, user, errorMessage];
}

// ─── Storage Keys ───

const String _kAccessTokenKey = 'access_token';
const String _kRefreshTokenKey = 'refresh_token';

// ─── Auth Notifier ───

class AuthNotifier extends StateNotifier<AuthState> {
  final Dio _dio;
  final FlutterSecureStorage _storage;

  AuthNotifier({
    required Dio dio,
    required FlutterSecureStorage storage,
  })  : _dio = dio,
        _storage = storage,
        super(const AuthState.initial()) {
    checkAuth();
  }

  Future<void> checkAuth() async {
    state = const AuthState.loading();
    try {
      final token = await _storage.read(key: _kAccessTokenKey);
      if (token == null || token.isEmpty) {
        state = const AuthState.unauthenticated();
        return;
      }

      final response = await _dio.get(Endpoints.me);
      final user = UserModel.fromJson(response.data as Map<String, dynamic>);
      state = AuthState.authenticated(user);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await _clearTokens();
        state = const AuthState.unauthenticated();
      } else {
        state = AuthState.error(
          e.response?.data?['message'] as String? ?? 'Помилка перевірки авторизації',
        );
      }
    } catch (e) {
      state = AuthState.error(e.toString());
    }
  }

  Future<void> login({required String email, required String password}) async {
    state = const AuthState.loading();
    try {
      final response = await _dio.post(
        Endpoints.login,
        data: {'email': email, 'password': password},
      );

      final data = response.data as Map<String, dynamic>;
      await _saveTokens(
        accessToken: data['accessToken'] as String,
        refreshToken: data['refreshToken'] as String,
      );

      final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      state = AuthState.authenticated(user);
    } on DioException catch (e) {
      state = AuthState.error(
        e.response?.data?['message'] as String? ?? 'Помилка входу',
      );
    } catch (e) {
      state = AuthState.error(e.toString());
    }
  }

  Future<void> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    state = const AuthState.loading();
    try {
      final response = await _dio.post(
        Endpoints.register,
        data: {
          'email': email,
          'password': password,
          'displayName': displayName,
        },
      );

      final data = response.data as Map<String, dynamic>;
      await _saveTokens(
        accessToken: data['accessToken'] as String,
        refreshToken: data['refreshToken'] as String,
      );

      final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      state = AuthState.authenticated(user);
    } on DioException catch (e) {
      state = AuthState.error(
        e.response?.data?['message'] as String? ?? 'Помилка реєстрації',
      );
    } catch (e) {
      state = AuthState.error(e.toString());
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post(Endpoints.logout);
    } catch (_) {
      // Ignore errors during logout
    }
    await _clearTokens();
    state = const AuthState.unauthenticated();
  }

  Future<void> refreshToken() async {
    try {
      final refreshToken = await _storage.read(key: _kRefreshTokenKey);
      if (refreshToken == null) {
        state = const AuthState.unauthenticated();
        return;
      }

      final response = await _dio.post(
        Endpoints.refresh,
        data: {'refreshToken': refreshToken},
      );

      final data = response.data as Map<String, dynamic>;
      await _saveTokens(
        accessToken: data['accessToken'] as String,
        refreshToken: data['refreshToken'] as String,
      );
    } on DioException catch (_) {
      await _clearTokens();
      state = const AuthState.unauthenticated();
    }
  }

  Future<void> updateFcmToken(String fcmToken) async {
    try {
      await _dio.post(
        Endpoints.fcmToken,
        data: {'token': fcmToken},
      );
    } catch (_) {
      // FCM token update failure is non-critical
    }
  }

  void updateUser(UserModel user) {
    if (state.isAuthenticated) {
      state = AuthState.authenticated(user);
    }
  }

  Future<void> _saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(key: _kAccessTokenKey, value: accessToken);
    await _storage.write(key: _kRefreshTokenKey, value: refreshToken);
  }

  Future<void> _clearTokens() async {
    await _storage.delete(key: _kAccessTokenKey);
    await _storage.delete(key: _kRefreshTokenKey);
  }
}

// ─── Providers ───

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final dio = ref.watch(dioProvider);
  final storage = ref.watch(flutterSecureStorageProvider);
  return AuthNotifier(dio: dio, storage: storage);
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(authNotifierProvider).isAuthenticated;
});

final currentUserProvider = Provider<UserModel?>((ref) {
  return ref.watch(authNotifierProvider).user;
});

final hasPairProvider = Provider<bool>((ref) {
  return ref.watch(authNotifierProvider).hasPair;
});
