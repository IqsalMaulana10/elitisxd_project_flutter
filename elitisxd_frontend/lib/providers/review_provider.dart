import 'package:flutter/material.dart';
import '../models/review_model.dart';
import '../repositories/review_repository.dart';
import '../services/review_service.dart';
import '../core/network/api_client.dart';

/// Provider handling Review operations and state.
class ReviewProvider extends ChangeNotifier {
  final ReviewRepository _reviewRepository = ReviewRepository(ReviewService(ApiClient()));

  List<ReviewModel> _movieReviews = [];
  List<ReviewModel> _userReviews = [];
  bool _isLoading = false;
  String? _errorMessage;

  // ─── Getters ──────────────────────────────────────────────
  List<ReviewModel> get movieReviews => _movieReviews;
  List<ReviewModel> get userReviews => _userReviews;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Calculate average rating of current movie reviews
  double get averageRating {
    if (_movieReviews.isEmpty) return 0.0;
    final total = _movieReviews.map((r) => r.rating).reduce((a, b) => a + b);
    return total / _movieReviews.length;
  }

  // ─── Fetch Methods ────────────────────────────────────────

  Future<void> fetchReviewsForMovie(int movieId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _movieReviews = await _reviewRepository.getReviews(movieId: movieId);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchReviewsForUser(int userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _userReviews = await _reviewRepository.getReviews(userId: userId);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ─── CRUD Operations ──────────────────────────────────────

  Future<bool> addReview({
    required int movieId,
    required String movieTitle,
    required String moviePoster,
    required double rating,
    required String reviewContent,
    int? userId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _reviewRepository.addReview(
        movieId: movieId,
        movieTitle: movieTitle,
        moviePoster: moviePoster,
        rating: rating,
        reviewContent: reviewContent,
      );

      if (success) {
        // Refresh movie reviews
        await fetchReviewsForMovie(movieId);
        if (userId != null) await fetchReviewsForUser(userId);
        return true;
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  Future<bool> updateReview({
    required int reviewId,
    required double rating,
    required String reviewContent,
    int? movieId, // Option to reload movie reviews
    int? userId,  // Option to reload user reviews
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _reviewRepository.updateReview(
        reviewId: reviewId,
        rating: rating,
        reviewContent: reviewContent,
      );

      if (success) {
        if (movieId != null) await fetchReviewsForMovie(movieId);
        if (userId != null) await fetchReviewsForUser(userId);
        return true;
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  Future<bool> deleteReview(int reviewId, {int? movieId, int? userId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _reviewRepository.deleteReview(reviewId);

      if (success) {
        if (movieId != null) _movieReviews.removeWhere((r) => r.id == reviewId);
        if (userId != null) _userReviews.removeWhere((r) => r.id == reviewId);
        return true;
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }
}
