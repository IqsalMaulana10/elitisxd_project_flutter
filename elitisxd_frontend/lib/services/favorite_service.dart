import '../core/network/api_client.dart';

/// Service class handling network request calls to Favorite endpoints.
class FavoriteService {
  final ApiClient _apiClient;

  FavoriteService(this._apiClient);

  Future<dynamic> getFavorites() async {
    return await _apiClient.get('/api/favorite/list');
  }

  Future<dynamic> addFavorite({
    required int movieId,
    required String movieTitle,
    required String moviePoster,
  }) async {
    return await _apiClient.post('/api/favorite/add', body: {
      'movie_id': movieId,
      'movie_title': movieTitle,
      'movie_poster': moviePoster,
    });
  }

  Future<dynamic> removeFavorite(int movieId) async {
    return await _apiClient.delete('/api/favorite/remove', body: {
      'movie_id': movieId,
    });
  }
}
