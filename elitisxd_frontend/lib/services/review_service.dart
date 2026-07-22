import '../core/network/api_client.dart';

/// Service class handling network request calls to Review endpoints (CRUD).
class ReviewService {
  final ApiClient _apiClient;

  ReviewService(this._apiClient);

  Future<dynamic> getReviews({int? movieId, int? userId}) async {
    String url = '/api/review/list';
    final params = <String>[];
    if (movieId != null) params.add('movie_id=$movieId');
    if (userId != null) params.add('user_id=$userId');
    if (params.isNotEmpty) url += '?${params.join('&')}';
    return await _apiClient.get(url);
  }

  Future<dynamic> addReview({
    required int movieId,
    required String movieTitle,
    required String moviePoster,
    required double rating,
    required String reviewContent,
  }) async {
    return await _apiClient.post('/api/review/add', body: {
      'movie_id': movieId,
      'rating': rating,
      'comment': reviewContent,
    });
  }

  Future<dynamic> updateReview({
    required int reviewId,
    required double rating,
    required String reviewContent,
  }) async {
    return await _apiClient.put('/api/review/update', body: {
      'id': reviewId,
      'rating': rating,
      'comment': reviewContent,
    });
  }

  Future<dynamic> deleteReview(int reviewId) async {
    return await _apiClient.delete('/api/review/remove', body: {
      'id': reviewId,
    });
  }
}
