import '../models/favorite_model.dart';
import '../services/favorite_service.dart';

/// Repository abstracting data flow for favorites.
class FavoriteRepository {
  final FavoriteService _favoriteService;

  FavoriteRepository(this._favoriteService);

  Future<List<FavoriteModel>> getFavorites() async {
    try {
      final response = await _favoriteService.getFavorites();
      if (response != null && response['success'] == true) {
        final List<dynamic> list = response['data'] ?? [];
        return list.map((json) => FavoriteModel.fromJson(json)).toList();
      }
    } catch (e) {
      print('FavoriteRepository: Error fetching favorites: $e');
    }
    return [];
  }

  Future<bool> addFavorite({
    required int movieId,
    required String movieTitle,
    required String moviePoster,
  }) async {
    try {
      final response = await _favoriteService.addFavorite(
        movieId: movieId,
        movieTitle: movieTitle,
        moviePoster: moviePoster,
      );
      return response != null && response['success'] == true;
    } catch (e) {
      print('FavoriteRepository: Error adding favorite: $e');
      return false;
    }
  }

  Future<bool> removeFavorite(int movieId) async {
    try {
      final response = await _favoriteService.removeFavorite(movieId);
      return response != null && response['success'] == true;
    } catch (e) {
      print('FavoriteRepository: Error removing favorite: $e');
      return false;
    }
  }
}
