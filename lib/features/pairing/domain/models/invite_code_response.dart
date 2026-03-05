class InviteCodeResponse {
  final String inviteCode;
  final DateTime expiresAt;

  const InviteCodeResponse({
    required this.inviteCode,
    required this.expiresAt,
  });

  factory InviteCodeResponse.fromJson(Map<String, dynamic> json) {
    return InviteCodeResponse(
      inviteCode: json['inviteCode'] as String,
      expiresAt: DateTime.parse(json['expiresAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'inviteCode': inviteCode,
      'expiresAt': expiresAt.toIso8601String(),
    };
  }
}
