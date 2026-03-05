class DateIdeaModel {
  final String title;
  final String idea;
  final List<String> tags;

  const DateIdeaModel({
    required this.title,
    required this.idea,
    this.tags = const [],
  });

  factory DateIdeaModel.fromJson(Map<String, dynamic> json) {
    return DateIdeaModel(
      title: json['title'] as String,
      idea: json['idea'] as String,
      tags: (json['tags'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'idea': idea,
      'tags': tags,
    };
  }

  @override
  String toString() => 'DateIdeaModel(title: $title, tags: $tags)';
}

class DateIdeaRequest {
  final String? preferences;
  final String? budget;
  final String? season;
  final String? duration;

  const DateIdeaRequest({
    this.preferences,
    this.budget,
    this.season,
    this.duration,
  });

  Map<String, dynamic> toJson() {
    return {
      if (preferences != null && preferences!.isNotEmpty)
        'preferences': preferences,
      if (budget != null) 'budget': budget,
      if (season != null) 'season': season,
      if (duration != null) 'duration': duration,
    };
  }
}
