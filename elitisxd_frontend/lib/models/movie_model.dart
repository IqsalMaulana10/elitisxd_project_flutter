/// Model representing Movie Entity (parsed from TMDB API / local DB).
class MovieModel {
  final int id;
  final String title;
  final String overview;
  final String posterPath;
  final String backdropPath;
  final String releaseDate;
  final double voteAverage;

  MovieModel({
    required this.id,
    required this.title,
    required this.overview,
    required this.posterPath,
    required this.backdropPath,
    required this.releaseDate,
    required this.voteAverage,
  });

  factory MovieModel.fromJson(Map<String, dynamic> json) {
    return MovieModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      title: json['title']?.toString() ?? '',
      overview: json['overview']?.toString() ?? '',
      posterPath:
          json['poster_url']?.toString() ??
          json['poster_path']?.toString() ??
          '',
      backdropPath:
          json['backdrop_url']?.toString() ??
          json['backdrop_path']?.toString() ??
          '',
      releaseDate: json['release_date']?.toString() ?? '',
      voteAverage: double.tryParse(
            (json['rating'] ?? json['vote_average'] ?? 0).toString(),
          ) ??
          0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'overview': overview,
      'poster_path': posterPath,
      'backdrop_path': backdropPath,
      'release_date': releaseDate,
      'vote_average': voteAverage,
    };
  }
}
