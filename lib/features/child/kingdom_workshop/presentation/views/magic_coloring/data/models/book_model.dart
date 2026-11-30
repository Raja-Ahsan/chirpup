class BookModel {
  final int id;
  final String name;
  final String slug;
  final int gameCategoryId;
  final String imageUrl;
  final String description;
  final String status;
  final bool isBook;

  const BookModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.gameCategoryId,
    required this.imageUrl,
    required this.description,
    required this.status,
    required this.isBook,
  });

  factory BookModel.fromJson(Map<String, dynamic> json) {
    return BookModel(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}') ?? 0,
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      gameCategoryId: json['game_category_id'] is int
          ? json['game_category_id']
          : int.tryParse('${json['game_category_id']}') ?? 0,
      imageUrl: json['image_url']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      isBook: json['is_book'] == true,
    );
  }
}