import 'package:couples_app/features/auth/domain/models/user_model.dart';

class PairingStatus {
  final bool isPaired;
  final String? coupleId;
  final UserModel? partner;

  const PairingStatus({
    required this.isPaired,
    this.coupleId,
    this.partner,
  });

  factory PairingStatus.fromJson(Map<String, dynamic> json) {
    return PairingStatus(
      isPaired: json['isPaired'] as bool,
      coupleId: json['coupleId'] as String?,
      partner: json['partner'] != null
          ? UserModel.fromJson(json['partner'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isPaired': isPaired,
      'coupleId': coupleId,
      'partner': partner?.toJson(),
    };
  }
}
