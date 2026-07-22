import '../models/watchlist_model.dart';
import '../services/watchlist_service.dart';

/// Repository abstracting data flow for watchlist items.
class WatchlistRepository {
  final WatchlistService _watchlistService;

  WatchlistRepository(this._watchlistService);

  Future<List<WatchlistModel>> getWatchlist() async {
    try {
      final response = await _watchlistService.getWatchlist();
      if (response != null && response['success'] == true) {
        final List<dynamic> list = response['data'] ?? [];
        return list.map((json) => WatchlistModel.fromJson(json)).toList();
      }
    } catch (e) {
      print('WatchlistRepository: Error fetching watchlist: $e');
    }
    return [];
  }

  Future<bool> addWatchlist({
    required int movieId,
    required String movieTitle,
    required String moviePoster,
  }) async {
    try {
      final response = await _watchlistService.addWatchlist(
        movieId: movieId,
        movieTitle: movieTitle,
        moviePoster: moviePoster,
      );
      return response != null && response['success'] == true;
    } catch (e) {
      print('WatchlistRepository: Error adding watchlist: $e');
      return false;
    }
  }

  Future<bool> removeWatchlist(int movieId) async {
    try {
      final response = await _watchlistService.removeWatchlist(movieId);
      return response != null && response['success'] == true;
    } catch (e) {
      print('WatchlistRepository: Error removing watchlist: $e');
      return false;
    }
  }
}
