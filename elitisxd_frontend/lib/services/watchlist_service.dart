import '../core/network/api_client.dart';

/// Service class handling network request calls to Watchlist endpoints.
class WatchlistService {
  final ApiClient _apiClient;

  WatchlistService(this._apiClient);

  Future<dynamic> getWatchlist() async {
    return await _apiClient.get('/api/watchlist/list');
  }

  Future<dynamic> addWatchlist({
    required int movieId,
    required String movieTitle,
    required String moviePoster,
  }) async {
    return await _apiClient.post('/api/watchlist/add', body: {
      'movie_id': movieId,
      'movie_title': movieTitle,
      'movie_poster': moviePoster,
    });
  }

  Future<dynamic> removeWatchlist(int movieId) async {
    return await _apiClient.delete('/api/watchlist/remove', body: {
      'movie_id': movieId,
    });
  }
}
