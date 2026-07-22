/// Model representing a Movie Review and Rating.
class ReviewModel {
  final int id;
  final int userId;
  final String username;
  final int movieId;
  final String movieTitle;
  final String moviePoster;
  final String reviewContent;
  final double rating;
  final String createdAt;

  ReviewModel({
    required this.id,
    required this.userId,
    required this.username,
    required this.movieId,
    required this.movieTitle,
    required this.moviePoster,
    required this.reviewContent,
    required this.rating,
    required this.createdAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    final user = json['user'] is Map
        ? Map<String, dynamic>.from(json['user'])
        : <String, dynamic>{};

    return ReviewModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      userId: int.tryParse(user['id'].toString()) ?? 0,
      username: user['name']?.toString() ?? '',
      movieId: int.tryParse(json['movie_id'].toString()) ?? 0,
      movieTitle: json['movie_title']?.toString() ?? '',
      moviePoster: json['movie_poster']?.toString() ?? '',
      reviewContent: json['comment']?.toString() ?? '',
      rating: double.tryParse(json['rating'].toString()) ?? 0.0,
      createdAt: json['created_at']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'username': username,
      'movie_id': movieId,
      'movie_title': movieTitle,
      'movie_poster': moviePoster,
      'review_content': reviewContent,
      'rating': rating,
      'created_at': createdAt,
    };
  }
}
