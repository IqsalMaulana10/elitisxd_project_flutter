/// Model representing Featured Movies that are curated by the Admin.
class FeaturedMovieModel {
  final int id;
  final int movieId;
  final String movieTitle;
  final String moviePoster;
  final String curatedReason;

  FeaturedMovieModel({
    required this.id,
    required this.movieId,
    required this.movieTitle,
    required this.moviePoster,
    required this.curatedReason,
  });

  factory FeaturedMovieModel.fromJson(Map<String, dynamic> json) {
    return FeaturedMovieModel(
      id: json['id'] ?? 0,
      movieId: json['movie_id'] ?? 0,
      movieTitle: json['movie_title'] ?? '',
      moviePoster: json['movie_poster'] ?? '',
      curatedReason: json['curated_reason'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'movie_id': movieId,
      'movie_title': movieTitle,
      'movie_poster': moviePoster,
      'curated_reason': curatedReason,
    };
  }
}
