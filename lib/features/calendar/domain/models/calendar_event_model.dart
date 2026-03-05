class CalendarEventModel {
  final String id;
  final String title;
  final String? description;
  final DateTime startAt;
  final DateTime? endAt;
  final bool isAllDay;
  final String? color;
  final String createdByUserId;
  final String createdByName;
  final DateTime createdAt;

  CalendarEventModel({
    required this.id,
    required this.title,
    this.description,
    required this.startAt,
    this.endAt,
    required this.isAllDay,
    this.color,
    required this.createdByUserId,
    required this.createdByName,
    required this.createdAt,
  });

  factory CalendarEventModel.fromJson(Map<String, dynamic> json) {
    return CalendarEventModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      startAt: DateTime.parse(json['startAt'] as String),
      endAt: json['endAt'] != null
          ? DateTime.parse(json['endAt'] as String)
          : null,
      isAllDay: json['isAllDay'] as bool,
      color: json['color'] as String?,
      createdByUserId: json['createdByUserId'] as String,
      createdByName: json['createdByName'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'startAt': startAt.toUtc().toIso8601String(),
      'endAt': endAt?.toUtc().toIso8601String(),
      'isAllDay': isAllDay,
      'color': color,
      'createdByUserId': createdByUserId,
      'createdByName': createdByName,
      'createdAt': createdAt.toUtc().toIso8601String(),
    };
  }

  CalendarEventModel copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? startAt,
    DateTime? endAt,
    bool? isAllDay,
    String? color,
    String? createdByUserId,
    String? createdByName,
    DateTime? createdAt,
  }) {
    return CalendarEventModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      startAt: startAt ?? this.startAt,
      endAt: endAt ?? this.endAt,
      isAllDay: isAllDay ?? this.isAllDay,
      color: color ?? this.color,
      createdByUserId: createdByUserId ?? this.createdByUserId,
      createdByName: createdByName ?? this.createdByName,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class CreateCalendarEventRequest {
  final String title;
  final String? description;
  final DateTime startAt;
  final DateTime? endAt;
  final bool isAllDay;
  final String? color;

  CreateCalendarEventRequest({
    required this.title,
    this.description,
    required this.startAt,
    this.endAt,
    required this.isAllDay,
    this.color,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'startAt': startAt.toUtc().toIso8601String(),
      'endAt': endAt?.toUtc().toIso8601String(),
      'isAllDay': isAllDay,
      'color': color,
    };
  }
}
