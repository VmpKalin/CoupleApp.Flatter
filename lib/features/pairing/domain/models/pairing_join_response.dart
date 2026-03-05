import 'package:couples_app/features/auth/domain/models/user_model.dart';

class PairingJoinResponse {
  final String coupleId;
  final UserModel partner;

  const PairingJoinResponse({
    required this.coupleId,
    required this.partner,
  });

  factory PairingJoinResponse.fromJson(Map<String, dynamic> json) {
    return PairingJoinResponse(
      coupleId: json['coupleId'] as String,
      partner: UserModel.fromJson(json['partner'] as Map<String, dynamic>),
    );
  }
}
