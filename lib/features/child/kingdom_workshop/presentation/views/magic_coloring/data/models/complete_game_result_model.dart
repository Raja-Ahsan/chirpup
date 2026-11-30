import 'package:equatable/equatable.dart';
class CompleteGameResultModel extends Equatable {
  final int id;
  final int stars;
  final int coins;
  final String imageUrl; 

  final bool isUpdate;

  const CompleteGameResultModel({
    required this.id,
    required this.stars,
    required this.coins,
    required this.imageUrl,
    this.isUpdate = false,
  });

  static int _toInt(dynamic v) {
    if (v is int) return v;
    return int.tryParse('${v ?? ''}') ?? 0;
  }

  factory CompleteGameResultModel.fromJson(
    Map<String, dynamic> json, {
    bool isUpdate = false,
  }) {
    return CompleteGameResultModel(
      id: _toInt(json['id']),
      stars: _toInt(json['stars_rating']),
      coins: _toInt(json['points']),
      imageUrl: '${json['sketch_complete_image_url'] ?? ''}',
      isUpdate: isUpdate,
    );
  }

  @override
  List<Object?> get props => [id, stars, coins, imageUrl, isUpdate];
}