import 'package:flutter/material.dart';
import '../models/movie_model.dart';
import '../repositories/movie_repository.dart';
import '../services/movie_service.dart';
import '../core/network/api_client.dart';

/// Provider handling Movie listings, details, and search logic.
class MovieProvider extends ChangeNotifier {
  final MovieRepository _movieRepository = MovieRepository(MovieService(ApiClient()));

  List<MovieModel> _trendingMovies = [];
  List<MovieModel> _popularMovies = [];
  List<MovieModel> _searchResults = [];
  bool _isLoading = false;
  bool _isSearching = false;
  String? _errorMessage;

  // ─── Getters ──────────────────────────────────────────────
  List<MovieModel> get trendingMovies => _trendingMovies;
  List<MovieModel> get popularMovies => _popularMovies;
  List<MovieModel> get searchResults => _searchResults;
  bool get isLoading => _isLoading;
  bool get isSearching => _isSearching;
  String? get errorMessage => _errorMessage;

  // ─── Fetch Methods ────────────────────────────────────────

  Future<void> fetchTrendingMovies() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _trendingMovies = await _movieRepository.getTrendingMovies();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchPopularMovies() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _popularMovies = await _movieRepository.getPopularMovies();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchMovies(String query) async {
    if (query.trim().isEmpty) {
      clearSearch();
      return;
    }

    _isSearching = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _searchResults = await _movieRepository.searchMovies(query);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  void clearSearch() {
    _searchResults = [];
    _isSearching = false;
    _errorMessage = null;
    notifyListeners();
  }

  Future<MovieModel?> fetchMovieDetail(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final movie = await _movieRepository.getMovieDetail(id);
      return movie;
    } catch (e) {
      _errorMessage = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
