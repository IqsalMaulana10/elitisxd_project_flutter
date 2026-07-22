import 'movie_model.dart';

/// Model representing Watchlist Movie mapping of a user.
class WatchlistModel {
  final int id;
  final int userId;
  final MovieModel movie;

  WatchlistModel({
    required this.id,
    required this.userId,
    required this.movie,
  });

  int get movieId => movie.id;
  String get movieTitle => movie.title;
  String get moviePoster => movie.posterPath;

  factory WatchlistModel.fromJson(Map<String, dynamic> json) {
    final movieJson = Map<String, dynamic>.from(
      json['movie'] as Map,
    );

    return WatchlistModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      userId: int.tryParse(json['user_id'].toString()) ?? 0,
      movie: MovieModel.fromJson(movieJson),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'movie': movie.toJson(),
    };
  }
}