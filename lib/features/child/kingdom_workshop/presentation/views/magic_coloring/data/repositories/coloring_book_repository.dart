import 'dart:convert';
import 'dart:typed_data';
import 'package:chirp_up_app/core/constants/api_constants.dart';
import 'package:chirp_up_app/core/services/api_service.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class ColoringBooksRepository {
  final ApiService _apiService = ApiService();

  Future<dynamic> getBooks({
    required int gameCategoryId,
    required int gameId,
    int? yearId,
  }) async {
    String query = 'game_category_id=$gameCategoryId&game_id=$gameId';
    if (yearId != null) {
      query += '&year_id=$yearId';
    }
    return await _apiService.getApi(
      '${ApiConstants.baseUrl}${ApiConstants.getGameTypes}?$query',
    );
  }

  Future<dynamic> startGame({
    required int gameCategoryId,
    int? yearId,
    int? bookId,
  }) async {
    String query = 'game_category_id=$gameCategoryId';
    if (yearId != null) {
      query += '&year_id=$yearId';
    }
    if (bookId != null) {
      query += '&book_id=$bookId';
    }
    return await _apiService.getApi(
      '${ApiConstants.baseUrl}${ApiConstants.startGame}?$query',
    );
  }

  Future<dynamic> getProgress({
    required int sketchTypeId,
    required int sketchImageId,
  }) async {
    final String query =
        'sketche_id=$sketchTypeId&sketche_image_id=$sketchImageId';
    return await _apiService.getApi(
      '${ApiConstants.baseUrl}${ApiConstants.completeGame}/view?$query',
    );
  }


  String _dateOnly(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)}';
  }

  Map<String, String> _drawingFields({
    required int childId, // API mein key `character_id`, value child ki id
    required int yearId,
    required int categoryId,
    required int gameCategoryId,
    required int sketchId,
    required int sketchImageId,
    required DateTime playDate,
    required Map<String, dynamic> cssStyleJson,
    int? moodId, // bookmark POST mein nahi jata
  }) {
    return {
      'character_id': '$childId',
      'year_id': '$yearId',
      'category_id': '$categoryId',
      'game_category_id': '$gameCategoryId',
      'sketche_id': '$sketchId',
      'sketche_image_id': '$sketchImageId',
      if (moodId != null) 'mood_id': '$moodId',
      'play_date': _dateOnly(playDate),
      'css_style_json': jsonEncode(cssStyleJson),
    };
  }

  http.MultipartFile _pngFile(Uint8List pngBytes) {
    return http.MultipartFile.fromBytes(
      'sketch_complete_image_url',
      pngBytes,
      filename: 'sketch_complete.png',
      contentType: MediaType('image', 'png'),
    );
  }

  // POST complete-game (multipart: fields + coloured PNG)
  Future<dynamic> completeGame({
    required int childId,
    required int yearId,
    required int categoryId,
    required int gameCategoryId,
    required int sketchId,
    required int sketchImageId,
    required Uint8List pngBytes,
    required int moodId,
    required DateTime playDate,
    required Map<String, dynamic> cssStyleJson,
  }) async {
    return await _apiService.postMultipartApi(
      '${ApiConstants.baseUrl}${ApiConstants.completeGame}',
      _drawingFields(
        childId: childId,
        yearId: yearId,
        categoryId: categoryId,
        gameCategoryId: gameCategoryId,
        sketchId: sketchId,
        sketchImageId: sketchImageId,
        playDate: playDate,
        cssStyleJson: cssStyleJson,
        moodId: moodId,
      ),
      [_pngFile(pngBytes)],
    );
  }

  // ── Bookmark ──
  Future<dynamic> getBookmarks({
    required int childId,
    required int yearId,
    required int categoryId,
    required int gameCategoryId,
  }) async {
    final String query =
        'character_id=$childId&year_id=$yearId&category_id=$categoryId&game_category_id=$gameCategoryId';
    return await _apiService.getApi(
      '${ApiConstants.baseUrl}${ApiConstants.bookmark}?$query',
    );
  }

  Future<dynamic> saveBookmark({
    required int childId,
    required int yearId,
    required int categoryId,
    required int gameCategoryId,
    required int sketchId,
    required int sketchImageId,
    required Uint8List pngBytes,
    required DateTime playDate,
    required Map<String, dynamic> cssStyleJson,
  }) async {
    return await _apiService.postMultipartApi(
      '${ApiConstants.baseUrl}${ApiConstants.bookmark}',
      _drawingFields(
        childId: childId,
        yearId: yearId,
        categoryId: categoryId,
        gameCategoryId: gameCategoryId,
        sketchId: sketchId,
        sketchImageId: sketchImageId,
        playDate: playDate,
        cssStyleJson: cssStyleJson,
      ),
      [_pngFile(pngBytes)],
    );
  }

  // PUT bookmark/{id} (body complete-game jaisi, mood_id ke sath)
  Future<dynamic> updateBookmark({
    required int bookmarkId,
    required int childId,
    required int yearId,
    required int categoryId,
    required int gameCategoryId,
    required int sketchId,
    required int sketchImageId,
    required Uint8List pngBytes,
    required int moodId,
    required DateTime playDate,
    required Map<String, dynamic> cssStyleJson,
  }) async {
    return await _apiService.putMultipartApi(
      '${ApiConstants.baseUrl}${ApiConstants.bookmark}/$bookmarkId',
      _drawingFields(
        childId: childId,
        yearId: yearId,
        categoryId: categoryId,
        gameCategoryId: gameCategoryId,
        sketchId: sketchId,
        sketchImageId: sketchImageId,
        playDate: playDate,
        cssStyleJson: cssStyleJson,
        moodId: moodId,
      ),
      [_pngFile(pngBytes)],
    );
  }

  // DELETE bookmark/{id}
  Future<dynamic> deleteBookmark(int bookmarkId) async {
    return await _apiService.deleteApi(
      '${ApiConstants.baseUrl}${ApiConstants.bookmark}/$bookmarkId',
    );
  }
}