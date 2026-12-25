class Chapter {
  const Chapter({
    required this.title,
    required this.startTime,
  });

  final String title;
  final Duration startTime;

  Map<String, dynamic> toJson() => {
        'title': title,
        'startTimeMs': startTime.inMilliseconds,
      };

  factory Chapter.fromJson(Map<String, dynamic> json) => Chapter(
        title: json['title'] as String? ?? 'Capítulo',
        startTime: Duration(milliseconds: json['startTimeMs'] as int? ?? 0),
      );
}
