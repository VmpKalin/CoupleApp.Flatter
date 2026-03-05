import 'package:dio/dio.dart';
import 'package:couples_app/core/api/endpoints.dart';
import 'package:couples_app/features/pairing/domain/models/invite_code_response.dart';
import 'package:couples_app/features/pairing/domain/models/pairing_join_response.dart';
import 'package:couples_app/features/pairing/domain/models/pairing_status.dart';

class PairingApi {
  final Dio _dio;

  PairingApi(this._dio);

  Future<InviteCodeResponse> createInviteCode() async {
    final response = await _dio.post(Endpoints.pairingCreate);
    return InviteCodeResponse.fromJson(response.data as Map<String, dynamic>);
  }

  Future<PairingJoinResponse> joinWithCode(String code) async {
    final response = await _dio.post(
      Endpoints.pairingJoin,
      data: {'inviteCode': code},
    );
    return PairingJoinResponse.fromJson(response.data as Map<String, dynamic>);
  }

  Future<PairingStatus> getStatus() async {
    final response = await _dio.get(Endpoints.pairingStatus);
    return PairingStatus.fromJson(response.data as Map<String, dynamic>);
  }
}
