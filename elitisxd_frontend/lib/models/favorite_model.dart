import 'movie_model.dart';

class FavoriteModel {
  final int id;
  final int userId;
  final MovieModel movie;

  const FavoriteModel({
    this.id = 0,
    this.userId = 0,
    required this.movie,
  });

  factory FavoriteModel.fromJson(Map<String, dynamic> json) {
    final dynamic rawMovie = json['movie'];

    Map<String, dynamic> movieJson;

    // Respons backend berbentuk:
    // { "id": ..., "movie": { ... } }
    if (rawMovie is Map<String, dynamic>) {
      movieJson = rawMovie;
    } else if (rawMovie is Map) {
      movieJson = Map<String, dynamic>.from(rawMovie);
    } else {
      // Fallback jika data film berada langsung di level utama.
      movieJson = {
        'id': json['movie_id'] ?? json['tmdb_movie_id'] ?? json['id'],
        'title': json['movie_title'] ?? json['title'] ?? '',
        'poster_url':
            json['movie_poster'] ??
            json['poster_url'] ??
            json['poster_path'] ??
            '',
        'backdrop_url':
            json['backdrop_url'] ??
            json['backdrop_path'] ??
            '',
        'overview': json['overview'] ?? '',
        'release_date': json['release_date'] ?? '',
        'rating': json['rating'] ?? json['vote_average'] ?? 0,
      };
    }

    return FavoriteModel(
      id: int.tryParse((json['id'] ?? 0).toString()) ?? 0,
      userId: int.tryParse((json['user_id'] ?? 0).toString()) ?? 0,
      movie: MovieModel.fromJson(movieJson),
    );
  }

  // Getter kompatibilitas agar kode lama tidak error.
  int get movieId => movie.id;
  String get movieTitle => movie.title;
  String get moviePoster => movie.posterPath;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'movie': movie.toJson(),
    };
  }
}