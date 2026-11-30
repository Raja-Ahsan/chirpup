class SketchTemplateModel {
  final String id;
  final String bookId;
  final String categoryId;
  final String name;
  final String assetUrl; // asset path ya network URL
  final String thumbnailUrl;
  final bool isLocked;

  // start_game ke naye fields
  final bool isPlay; // bachay ne kabhi ye sketch khela hai
  final String? completedImageUrl; // sketch_complete_image_url (null = nahi)

  const SketchTemplateModel({
    required this.id,
    required this.bookId,
    required this.categoryId,
    required this.name,
    required this.assetUrl,
    required this.thumbnailUrl,
    this.isLocked = false,
    this.isPlay = false,
    this.completedImageUrl,
  });

  bool get hasCompletedImage =>
      completedImageUrl != null && completedImageUrl!.isNotEmpty;

  factory SketchTemplateModel.fromJson(Map<String, dynamic> json) {
    return SketchTemplateModel(
      id: json['id'] as String,
      bookId: json['bookId'] as String,
      categoryId: json['categoryId'] as String,
      name: json['name'] as String,
      assetUrl: json['assetUrl'] as String,
      thumbnailUrl: json['thumbnailUrl'] as String,
      isLocked: json['isLocked'] as bool? ?? false,
      isPlay: json['isPlay'] as bool? ?? false,
      completedImageUrl: json['completedImageUrl'] as String?,
    );
  }

  static bool _asBool(dynamic v) =>
      v == true || v == 1 || v == '1' || v == 'true';

  // start_game response ka andar wala sketch object
  factory SketchTemplateModel.fromApi(
    Map<String, dynamic> json, {
    required String categoryId,
    required String bookId,
  }) {
    final String url = json['image_url']?.toString() ?? '';
    final String done = json['sketch_complete_image_url']?.toString() ?? '';
    return SketchTemplateModel(
      id: '${json['id']}',
      bookId: bookId,
      categoryId: categoryId,
      name: json['name']?.toString() ?? '',
      assetUrl: url,
      thumbnailUrl: url,
      isPlay: _asBool(json['is_play']),
      completedImageUrl: done.isEmpty ? null : done,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'bookId': bookId,
    'categoryId': categoryId,
    'name': name,
    'assetUrl': assetUrl,
    'thumbnailUrl': thumbnailUrl,
    'isLocked': isLocked,
    'isPlay': isPlay,
    'completedImageUrl': completedImageUrl,
  };
}