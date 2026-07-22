import 'package:flutter/material.dart';
import '../models/watchlist_model.dart';
import '../models/movie_model.dart';
import '../repositories/watchlist_repository.dart';
import '../services/watchlist_service.dart';
import '../core/network/api_client.dart';

/// Provider handling Watchlist logic and status checks.
class WatchlistProvider extends ChangeNotifier {
  final WatchlistRepository _watchlistRepository = WatchlistRepository(WatchlistService(ApiClient()));

  List<WatchlistModel> _watchlist = [];
  bool _isLoading = false;
  String? _errorMessage;

  // ─── Getters ──────────────────────────────────────────────
  List<WatchlistModel> get watchlist => _watchlist;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // ─── Verification Check ───────────────────────────────────
  bool isInWatchlist(int movieId) {
    return _watchlist.any((w) => w.movieId == movieId);
  }

  // ─── Fetch Watchlist ──────────────────────────────────────
  Future<void> fetchWatchlist() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _watchlist = await _watchlistRepository.getWatchlist();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ─── Add Watchlist ────────────────────────────────────────
  Future<bool> addWatchlist(MovieModel movie) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _watchlistRepository.addWatchlist(
        movieId: movie.id,
        movieTitle: movie.title,
        moviePoster: movie.posterPath,
      );

      if (success) {
        // Optimistic UI update
      _watchlist.add(
        WatchlistModel(
          id: 0,
          userId: 0,
          movie: movie,
        ),
      );
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // ─── Remove Watchlist ─────────────────────────────────────
  Future<bool> removeWatchlist(int movieId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _watchlistRepository.removeWatchlist(movieId);

      if (success) {
        _watchlist.removeWhere((w) => w.movieId == movieId);
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }
}
