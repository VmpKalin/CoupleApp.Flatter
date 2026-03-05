enum ReminderType { flowers, date, anniversary, custom }

extension ReminderTypeX on ReminderType {
  String get emoji => switch (this) {
    ReminderType.flowers => '💐',
    ReminderType.date => '💑',
    ReminderType.anniversary => '🎉',
    ReminderType.custom => '🔔',
  };

  String get label => switch (this) {
    ReminderType.flowers => 'Квіти',
    ReminderType.date => 'Побачення',
    ReminderType.anniversary => 'Річниця',
    ReminderType.custom => 'Інше',
  };

  String get apiValue => name[0].toUpperCase() + name.substring(1);

  String get defaultTitle => switch (this) {
    ReminderType.flowers => 'Купити квіти 💐',
    ReminderType.date => 'Запланувати побачення 💑',
    ReminderType.anniversary => '',
    ReminderType.custom => '',
  };
}

ReminderType reminderTypeFromApi(String value) {
  return ReminderType.values.firstWhere(
    (e) => e.apiValue.toLowerCase() == value.toLowerCase(),
    orElse: () => ReminderType.custom,
  );
}

class ReminderModel {
  final String id;
  final ReminderType type;
  final String title;
  final DateTime remindAt;
  final bool isRecurring;
  final String? recurrenceRule;
  final bool isSent;
  final String createdByUserId;
  final String createdByName;
  final DateTime createdAt;

  const ReminderModel({
    required this.id,
    required this.type,
    required this.title,
    required this.remindAt,
    this.isRecurring = false,
    this.recurrenceRule,
    this.isSent = false,
    required this.createdByUserId,
    required this.createdByName,
    required this.createdAt,
  });

  Duration get timeUntil => remindAt.difference(DateTime.now());

  String get countdownText {
    final diff = timeUntil;
    if (diff.isNegative) return 'Минуло';
    if (diff.inDays > 0) {
      return 'через ${diff.inDays} ${_daysLabel(diff.inDays)}';
    }
    if (diff.inHours > 0) {
      return 'через ${diff.inHours} ${_hoursLabel(diff.inHours)}';
    }
    return 'через ${diff.inMinutes} хв';
  }

  static String _daysLabel(int n) {
    if (n % 10 == 1 && n % 100 != 11) return 'день';
    if (n % 10 >= 2 && n % 10 <= 4 && (n % 100 < 10 || n % 100 >= 20)) {
      return 'дні';
    }
    return 'днів';
  }

  static String _hoursLabel(int n) {
    if (n % 10 == 1 && n % 100 != 11) return 'годину';
    if (n % 10 >= 2 && n % 10 <= 4 && (n % 100 < 10 || n % 100 >= 20)) {
      return 'години';
    }
    return 'годин';
  }

  factory ReminderModel.fromJson(Map<String, dynamic> json) {
    return ReminderModel(
      id: json['id'] as String,
      type: reminderTypeFromApi(json['type'] as String),
      title: json['title'] as String,
      remindAt: DateTime.parse(json['remindAt'] as String),
      isRecurring: json['isRecurring'] as bool? ?? false,
      recurrenceRule: json['recurrenceRule'] as String?,
      isSent: json['isSent'] as bool? ?? false,
      createdByUserId: json['createdByUserId'] as String,
      createdByName: json['createdByName'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.apiValue,
      'title': title,
      'remindAt': remindAt.toIso8601String(),
      'isRecurring': isRecurring,
      'recurrenceRule': recurrenceRule,
      'isSent': isSent,
      'createdByUserId': createdByUserId,
      'createdByName': createdByName,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReminderModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'ReminderModel(id: $id, type: ${type.name}, title: $title)';
}
