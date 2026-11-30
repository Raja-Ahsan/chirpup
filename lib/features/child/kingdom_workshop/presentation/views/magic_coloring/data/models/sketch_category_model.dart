class SketchCategoryModel {
  final String id;
  final String iconPath;
  final String? selectedIconPath;
  final String name; // game type ka naam, jaise "9plus"
  final int points;

  const SketchCategoryModel({
    required this.id,
    required this.iconPath,
    this.selectedIconPath,
    this.name = '',
    this.points = 0,
  });

  String get activeIconPath =>
      (selectedIconPath != null && selectedIconPath!.isNotEmpty)
      ? selectedIconPath!
      : iconPath;

  factory SketchCategoryModel.fromJson(Map<String, dynamic> json) {
    return SketchCategoryModel(
      id: json['id'] as String,
      iconPath: json['iconPath'] as String,
      selectedIconPath: json['selectedIconPath'] as String?,
      name: json['name']?.toString() ?? '',
      points: int.tryParse('${json['points']}') ?? 0,
    );
  }

  // start_game response ka category (game type) object
  factory SketchCategoryModel.fromApi(Map<String, dynamic> json) {
    String unselected = json['sketch_image_url']?.toString() ?? '';
    if (unselected.isEmpty) {
      unselected = json['image_url']?.toString() ?? '';
    }
    final String selected = json['color_image_url']?.toString() ?? '';

    return SketchCategoryModel(
      id: '${json['id']}',
      iconPath: unselected,
      selectedIconPath: selected.isEmpty ? null : selected,
      name: json['name']?.toString() ?? '',
      points: int.tryParse('${json['points']}') ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'iconPath': iconPath,
    'selectedIconPath': selectedIconPath,
    'name': name,
    'points': points,
  };
}