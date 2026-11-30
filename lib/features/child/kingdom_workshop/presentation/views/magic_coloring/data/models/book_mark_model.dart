import 'dart:convert';
import 'package:equatable/equatable.dart';

/// Bookmark par chalne wala kaam (save / edit / delete)
enum BookmarkOp { none, saving, updating, deleting }

/// Aakhri bookmark action ka natija. `token` har baar naya hota hai taake
/// same message dobara aaye tab bhi listener fire ho.
class BookmarkActionResult extends Equatable {
  final BookmarkOp op;
  final bool success;
  final String message;
  final int token;

  const BookmarkActionResult({
    required this.op,
    required this.success,
    required this.message,
    required this.token,
  });

  factory BookmarkActionResult.of(BookmarkOp op, bool success, String message) {
    return BookmarkActionResult(
      op: op,
      success: success,
      message: message,
      token: DateTime.now().microsecondsSinceEpoch,
    );
  }

  @override
  List<Object?> get props => [op, success, message, token];
}

/// GET bookmark ke `data[]` ka ek item (My Drawing ka ek card)
class BookmarkModel extends Equatable {
  final String id;
  final int childId;
  final int yearId;
  final int categoryId;
  final int gameCategoryId;
  final int sketchId; // `sketche_id`       -> sketch type (jaise 20)
  final int sketchImageId; // `sketche_image_id` -> asal sketch image (jaise 98)
  final String imageUrl; // `sketch_complete_image_url`
  final String playDate;
  final Map<String, dynamic> cssStyleJson;
  final Map<String, dynamic> sketchJson; // response ka `sketch` object

  const BookmarkModel({
    required this.id,
    required this.childId,
    required this.yearId,
    required this.categoryId,
    required this.gameCategoryId,
    required this.sketchId,
    required this.sketchImageId,
    required this.imageUrl,
    required this.playDate,
    required this.cssStyleJson,
    required this.sketchJson,
  });

  // My Drawing ki purani UI isi naam se image padhti hai
  String get coloredImageUrl => imageUrl;

  static int _toInt(dynamic v) {
    if (v is int) return v;
    return int.tryParse('${v ?? ''}') ?? 0;
  }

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

  factory BookmarkModel.fromJson(Map<String, dynamic> json) {
    return BookmarkModel(
      id: '${json['id'] ?? ''}',
      childId: _toInt(json['child_id']),
      yearId: _toInt(json['year_id']),
      categoryId: _toInt(json['category_id']),
      gameCategoryId: _toInt(json['game_category_id']),
      sketchId: _toInt(json['sketche_id']),
      sketchImageId: _toInt(json['sketche_image_id']),
      imageUrl: '${json['sketch_complete_image_url'] ?? ''}',
      playDate: '${json['play_date'] ?? ''}',
      cssStyleJson: _toMap(json['css_style_json']),
      sketchJson: _toMap(json['sketch']),
    );
  }

  @override
  List<Object?> get props => [
    id,
    childId,
    yearId,
    categoryId,
    gameCategoryId,
    sketchId,
    sketchImageId,
    imageUrl,
    playDate,
    cssStyleJson,
    sketchJson,
  ];
}