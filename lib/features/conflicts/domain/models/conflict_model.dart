class ConflictPointModel {
  final String id;
  final String trigger;
  final String? description;
  final String reportedByUserId;
  final String reportedByName;
  final DateTime? resolvedAt;
  final DateTime createdAt;

  bool get isResolved => resolvedAt != null;

  const ConflictPointModel({
    required this.id,
    required this.trigger,
    this.description,
    required this.reportedByUserId,
    required this.reportedByName,
    this.resolvedAt,
    required this.createdAt,
  });

  factory ConflictPointModel.fromJson(Map<String, dynamic> json) {
    return ConflictPointModel(
      id: json['id'] as String,
      trigger: json['trigger'] as String,
      description: json['description'] as String?,
      reportedByUserId: json['reportedByUserId'] as String,
      reportedByName: json['reportedByName'] as String,
      resolvedAt: json['resolvedAt'] != null
          ? DateTime.parse(json['resolvedAt'] as String)
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'trigger': trigger,
      'description': description,
      'reportedByUserId': reportedByUserId,
      'reportedByName': reportedByName,
      'resolvedAt': resolvedAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  ConflictPointModel copyWith({
    DateTime? resolvedAt,
  }) {
    return ConflictPointModel(
      id: id,
      trigger: trigger,
      description: description,
      reportedByUserId: reportedByUserId,
      reportedByName: reportedByName,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      createdAt: createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConflictPointModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'ConflictPointModel(id: $id, trigger: $trigger, resolved: $isResolved)';
}
