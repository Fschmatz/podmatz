import 'dart:convert';
import 'dart:typed_data';

import 'chapter.dart';

class Episode {
  const Episode({
    required this.channel,
    required this.title,
    required this.image,
    required this.total,
    required this.listened,
    this.filePath,
    this.imageBytes,
    this.chapters = const [],
    this.customSpeed,
    this.skipSilenceOverride,
  });

  final String channel;
  final String title;
  final String image;
  final Duration total;
  final Duration listened;
  final String? filePath;
  final Uint8List? imageBytes;
  final List<Chapter> chapters;
  final double? customSpeed;
  final bool? skipSilenceOverride;

  Episode copyWith({
    String? channel,
    String? title,
    String? image,
    Duration? total,
    Duration? listened,
    String? filePath,
    Uint8List? imageBytes,
    List<Chapter>? chapters,
    double? customSpeed,
    bool clearCustomSpeed = false,
    bool? skipSilenceOverride,
    bool clearSkipSilenceOverride = false,
  }) {
    return Episode(
      channel: channel ?? this.channel,
      title: title ?? this.title,
      image: image ?? this.image,
      total: total ?? this.total,
      listened: listened ?? this.listened,
      filePath: filePath ?? this.filePath,
      imageBytes: imageBytes ?? this.imageBytes,
      chapters: chapters ?? this.chapters,
      customSpeed: clearCustomSpeed ? null : (customSpeed ?? this.customSpeed),
      skipSilenceOverride: clearSkipSilenceOverride ? null : (skipSilenceOverride ?? this.skipSilenceOverride),
    );
  }

  Map<String, dynamic> toJson() => {
        'channel': channel,
        'title': title,
        'image': image,
        'totalMs': total.inMilliseconds,
        'listenedMs': listened.inMilliseconds,
        'filePath': filePath,
        if (imageBytes != null) 'imageBytes': base64Encode(imageBytes!),
        'chapters': chapters.map((c) => c.toJson()).toList(),
        if (customSpeed != null) 'customSpeed': customSpeed,
        if (skipSilenceOverride != null) 'skipSilenceOverride': skipSilenceOverride,
      };

  factory Episode.fromJson(Map<String, dynamic> json) => Episode(
        channel: json['channel'] as String? ?? '',
        title: json['title'] as String? ?? '',
        image: json['image'] as String? ?? '',
        total: Duration(milliseconds: json['totalMs'] as int? ?? 0),
        listened: Duration(milliseconds: json['listenedMs'] as int? ?? 0),
        filePath: json['filePath'] as String?,
        imageBytes: json['imageBytes'] != null ? base64Decode(json['imageBytes'] as String) : null,
        chapters: (json['chapters'] as List<dynamic>?)?.map((c) => Chapter.fromJson(c as Map<String, dynamic>)).toList() ?? const [],
        customSpeed: (json['customSpeed'] as num?)?.toDouble(),
        skipSilenceOverride: json['skipSilenceOverride'] as bool?,
      );
}
