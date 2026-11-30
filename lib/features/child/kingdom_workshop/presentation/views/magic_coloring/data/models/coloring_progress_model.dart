import 'dart:convert';

class ColoringProgressModel {
  final String id;
  final int sketchId;
  final int sketchImageId; 
  final String imageUrl; 
  final Map<String, dynamic> cssStyleJson;
  final int starsRating;
  final int points;
  final String playDate;

  const ColoringProgressModel({
    required this.id,
    required this.sketchId,
    required this.sketchImageId,
    required this.imageUrl,
    required this.cssStyleJson,
    this.starsRating = 0,
    this.points = 0,
    this.playDate = '',
  });

  bool get hasImage => imageUrl.isNotEmpty;

  static int _toInt(dynamic v) {
    if (v is int) return v;
    return int.tryParse('${v ?? ''}') ?? 0;
  }

  // css_style_json Map bhi aa sakta hai aur JSON string bhi
  static Map<String, dynamic> _toMap(dynamic v) {
    if (v is Map) return Map<String, dynamic>.from(v);
    if (v is String && v.trim().isNotEmpty) {
      try {
        final dynamic decoded = jsonDecode(v);
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
      } catch (_) {}
    }
    return <String, dynamic>{};
  }

  factory ColoringProgressModel.fromJson(Map<String, dynamic> json) {
    return ColoringProgressModel(
      id: '${json['id'] ?? ''}',
      sketchId: _toInt(json['sketche_id']),
      sketchImageId: _toInt(json['sketche_image_id']),
      imageUrl: '${json['sketch_complete_image_url'] ?? ''}',
      cssStyleJson: _toMap(json['css_style_json']),
      starsRating: _toInt(json['stars_rating']),
      points: _toInt(json['points']),
      playDate: '${json['play_date'] ?? ''}',
    );
  }
}