enum AppreciationCategory { words, actions, gifts, time, touch }

extension AppreciationCategoryX on AppreciationCategory {
  String get emoji => switch (this) {
    AppreciationCategory.words => '🗣️',
    AppreciationCategory.actions => '🤝',
    AppreciationCategory.gifts => '🎁',
    AppreciationCategory.time => '⏰',
    AppreciationCategory.touch => '🤗',
  };

  String get label => switch (this) {
    AppreciationCategory.words => 'Слова',
    AppreciationCategory.actions => 'Вчинки',
    AppreciationCategory.gifts => 'Подарунки',
    AppreciationCategory.time => 'Час',
    AppreciationCategory.touch => 'Близькість',
  };

  String get apiValue => name[0].toUpperCase() + name.substring(1);
}

AppreciationCategory appreciationCategoryFromApi(String value) {
  return AppreciationCategory.values.firstWhere(
    (e) => e.apiValue.toLowerCase() == value.toLowerCase(),
    orElse: () => AppreciationCategory.words,
  );
}

class AppreciationNoteModel {
  final String id;
  final String text;
  final AppreciationCategory category;
  final String fromUserId;
  final String fromUserName;
  final String? fromUserAvatarUrl;
  final String toUserId;
  final String toUserName;
  final DateTime createdAt;

  const AppreciationNoteModel({
    required this.id,
    required this.text,
    required this.category,
    required this.fromUserId,
    required this.fromUserName,
    this.fromUserAvatarUrl,
    required this.toUserId,
    required this.toUserName,
    required this.createdAt,
  });

  factory AppreciationNoteModel.fromJson(Map<String, dynamic> json) {
    return AppreciationNoteModel(
      id: json['id'] as String,
      text: json['text'] as String,
      category: appreciationCategoryFromApi(json['category'] as String),
      fromUserId: json['fromUserId'] as String,
      fromUserName: json['fromUserName'] as String,
      fromUserAvatarUrl: json['fromUserAvatarUrl'] as String?,
      toUserId: json['toUserId'] as String,
      toUserName: json['toUserName'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'category': category.apiValue,
      'fromUserId': fromUserId,
      'fromUserName': fromUserName,
      'fromUserAvatarUrl': fromUserAvatarUrl,
      'toUserId': toUserId,
      'toUserName': toUserName,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppreciationNoteModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'AppreciationNoteModel(id: $id, category: ${category.name}, text: $text)';
}
