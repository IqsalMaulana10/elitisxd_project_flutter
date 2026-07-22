import '../models/review_model.dart';
import '../services/review_service.dart';

/// Repository abstracting data flow for reviews.
class ReviewRepository {
  final ReviewService _reviewService;

  ReviewRepository(this._reviewService);

  Future<List<ReviewModel>> getReviews({int? movieId, int? userId}) async {
    try {
      final response = await _reviewService.getReviews(
        movieId: movieId,
        userId: userId,
      );

      print('REVIEW RAW RESPONSE: $response');

      if (response != null && response['success'] == true) {
        final List<dynamic> list = response['data'] ?? [];

        return list
            .map((json) => ReviewModel.fromJson(json))
            .toList();
      }
    } catch (e) {
      print('ReviewRepository: Error fetching reviews: $e');
    }

    return [];
  }


  Future<bool> addReview({
    required int movieId,
    required String movieTitle,
    required String moviePoster,
    required double rating,
    required String reviewContent,
  }) async {
    try {
      final response = await _reviewService.addReview(
        movieId: movieId,
        movieTitle: movieTitle,
        moviePoster: moviePoster,
        rating: rating,
        reviewContent: reviewContent,
      );
      return response != null && response['success'] == true;
    } catch (e) {
      print('ReviewRepository: Error adding review: $e');
      return false;
    }
  }

  Future<bool> updateReview({
    required int reviewId,
    required double rating,
    required String reviewContent,
  }) async {
    try {
      final response = await _reviewService.updateReview(
        reviewId: reviewId,
        rating: rating,
        reviewContent: reviewContent,
      );
      return response != null && response['success'] == true;
    } catch (e) {
      print('ReviewRepository: Error updating review: $e');
      return false;
    }
  }

  Future<bool> deleteReview(int reviewId) async {
    try {
      final response = await _reviewService.deleteReview(reviewId);
      return response != null && response['success'] == true;
    } catch (e) {
      print('ReviewRepository: Error deleting review: $e');
      return false;
    }
  }
}
