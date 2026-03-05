class EventRequestModel {
  final String id;
  final String title;
  final String? description;
  final DateTime? proposedDate;
  final String status;
  final String proposedByUserId;
  final String proposedByName;
  final DateTime createdAt;
  final DateTime? respondedAt;

  EventRequestModel({
    required this.id,
    required this.title,
    this.description,
    this.proposedDate,
    required this.status,
    required this.proposedByUserId,
    required this.proposedByName,
    required this.createdAt,
    this.respondedAt,
  });

  bool get isPending => status == 'Pending';
  bool get isAccepted => status == 'Accepted';
  bool get isDeclined => status == 'Declined';

  factory EventRequestModel.fromJson(Map<String, dynamic> json) {
    return EventRequestModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      proposedDate: json['proposedDate'] != null
          ? DateTime.parse(json['proposedDate'] as String)
          : null,
      status: json['status'] as String,
      proposedByUserId: json['proposedByUserId'] as String,
      proposedByName: json['proposedByName'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      respondedAt: json['respondedAt'] != null
          ? DateTime.parse(json['respondedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'proposedDate': proposedDate?.toUtc().toIso8601String(),
      'status': status,
      'proposedByUserId': proposedByUserId,
      'proposedByName': proposedByName,
      'createdAt': createdAt.toUtc().toIso8601String(),
      'respondedAt': respondedAt?.toUtc().toIso8601String(),
    };
  }
}

class CreateEventRequestRequest {
  final String title;
  final String? description;
  final DateTime? proposedDate;

  CreateEventRequestRequest({
    required this.title,
    this.description,
    this.proposedDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'proposedDate': proposedDate?.toUtc().toIso8601String(),
    };
  }
}
