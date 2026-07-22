import 'package:flutter/material.dart';
import '../models/favorite_model.dart';
import '../models/movie_model.dart';
import '../repositories/favorite_repository.dart';
import '../services/favorite_service.dart';
import '../core/network/api_client.dart';

/// Provider handling Favorite list logic and status checks.
class FavoriteProvider extends ChangeNotifier {
  final FavoriteRepository _favoriteRepository = FavoriteRepository(FavoriteService(ApiClient()));

  List<FavoriteModel> _favorites = [];
  bool _isLoading = false;
  String? _errorMessage;

  // ─── Getters ──────────────────────────────────────────────
  List<FavoriteModel> get favorites => _favorites;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // ─── Verification Check ───────────────────────────────────
  bool isFavorite(int movieId) {
    return _favorites.any((f) => f.movieId == movieId);
  }

  // ─── Fetch Favorites ──────────────────────────────────────
  Future<void> fetchFavorites() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _favorites = await _favoriteRepository.getFavorites();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ─── Add Favorite ─────────────────────────────────────────
  Future<bool> addFavorite(MovieModel movie) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _favoriteRepository.addFavorite(
        movieId: movie.id,
        movieTitle: movie.title,
        moviePoster: movie.posterPath,
      );

      if (success) {
        // Optimistic UI update
        _favorites.add(
          FavoriteModel(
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

  // ─── Remove Favorite ──────────────────────────────────────
  Future<bool> removeFavorite(int movieId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _favoriteRepository.removeFavorite(movieId);

      if (success) {
        _favorites.removeWhere((f) => f.movieId == movieId);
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
