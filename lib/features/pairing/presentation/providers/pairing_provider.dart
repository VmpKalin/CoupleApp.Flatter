import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:couples_app/core/api/api_client.dart';
import 'package:couples_app/features/pairing/data/pairing_api.dart';
import 'package:couples_app/features/pairing/domain/models/invite_code_response.dart';
import 'package:couples_app/features/pairing/domain/models/pairing_join_response.dart';
import 'package:couples_app/features/pairing/domain/models/pairing_status.dart';

enum PairingActionStatus { idle, loading, success, error }

class PairingState {
  final PairingActionStatus status;
  final PairingStatus? pairingStatus;
  final InviteCodeResponse? inviteCode;
  final PairingJoinResponse? joinResult;
  final String? errorMessage;

  const PairingState({
    this.status = PairingActionStatus.idle,
    this.pairingStatus,
    this.inviteCode,
    this.joinResult,
    this.errorMessage,
  });

  PairingState copyWith({
    PairingActionStatus? status,
    PairingStatus? pairingStatus,
    InviteCodeResponse? inviteCode,
    PairingJoinResponse? joinResult,
    String? errorMessage,
  }) {
    return PairingState(
      status: status ?? this.status,
      pairingStatus: pairingStatus ?? this.pairingStatus,
      inviteCode: inviteCode ?? this.inviteCode,
      joinResult: joinResult ?? this.joinResult,
      errorMessage: errorMessage,
    );
  }

  bool get isLoading => status == PairingActionStatus.loading;
  bool get isPaired => pairingStatus?.isPaired ?? false;
}

class PairingNotifier extends StateNotifier<PairingState> {
  final PairingApi _pairingApi;

  PairingNotifier({required PairingApi pairingApi})
      : _pairingApi = pairingApi,
        super(const PairingState());

  Future<void> checkStatus() async {
    state = state.copyWith(status: PairingActionStatus.loading, errorMessage: null);

    try {
      final status = await _pairingApi.getStatus();
      state = state.copyWith(
        status: PairingActionStatus.success,
        pairingStatus: status,
      );
    } on DioException catch (e) {
      state = state.copyWith(
        status: PairingActionStatus.error,
        errorMessage: _extractError(e),
      );
    } catch (_) {
      state = state.copyWith(
        status: PairingActionStatus.error,
        errorMessage: 'Не вдалося перевірити статус пари.',
      );
    }
  }

  Future<void> createInviteCode() async {
    state = state.copyWith(status: PairingActionStatus.loading, errorMessage: null);

    try {
      final code = await _pairingApi.createInviteCode();
      state = state.copyWith(
        status: PairingActionStatus.success,
        inviteCode: code,
      );
    } on DioException catch (e) {
      state = state.copyWith(
        status: PairingActionStatus.error,
        errorMessage: _extractError(e),
      );
    } catch (_) {
      state = state.copyWith(
        status: PairingActionStatus.error,
        errorMessage: 'Не вдалося створити код запрошення.',
      );
    }
  }

  Future<void> joinWithCode(String code) async {
    state = state.copyWith(status: PairingActionStatus.loading, errorMessage: null);

    try {
      final result = await _pairingApi.joinWithCode(code.trim().toUpperCase());
      state = state.copyWith(
        status: PairingActionStatus.success,
        joinResult: result,
        pairingStatus: PairingStatus(
          isPaired: true,
          coupleId: result.coupleId,
          partner: result.partner,
        ),
      );
    } on DioException catch (e) {
      state = state.copyWith(
        status: PairingActionStatus.error,
        errorMessage: _extractError(e),
      );
    } catch (_) {
      state = state.copyWith(
        status: PairingActionStatus.error,
        errorMessage: 'Не вдалося приєднатися за кодом.',
      );
    }
  }

  void resetError() {
    state = state.copyWith(errorMessage: null, status: PairingActionStatus.idle);
  }

  String _extractError(DioException e) {
    final data = e.response?.data;
    if (data is Map<String, dynamic> && data.containsKey('message')) {
      return data['message'] as String;
    }
    switch (e.response?.statusCode) {
      case 404:
        return 'Код не знайдено або він вже недійсний.';
      case 409:
        return 'Ви вже у парі.';
      case 410:
        return 'Термін дії коду вичерпано.';
      default:
        return 'Помилка з\'єднання. Перевірте інтернет.';
    }
  }
}

final pairingApiProvider = Provider<PairingApi>((ref) {
  final dio = ref.watch(dioProvider);
  return PairingApi(dio);
});

final pairingProvider =
    StateNotifierProvider<PairingNotifier, PairingState>((ref) {
  final pairingApi = ref.watch(pairingApiProvider);
  return PairingNotifier(pairingApi: pairingApi);
});
