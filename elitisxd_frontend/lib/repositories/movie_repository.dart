import '../models/movie_model.dart';
import '../services/movie_service.dart';

/// Repository abstracting data flow for movies (TMDB and Local).
class MovieRepository {
  final MovieService _movieService;

  MovieRepository(this._movieService);

  Future<List<MovieModel>> getTrendingMovies() async {
    try {
      final response = await _movieService.getTrendingMovies();
      print('TRENDING RAW: $response');
print('TRENDING TYPE: ${response.runtimeType}');

      if (response != null && response['success'] == true) {
        final List<dynamic> list =
            response['data']?['results'] ?? [];

        return list
            .map((json) => MovieModel.fromJson(json))
            .toList();
      }
    } catch (e) {
      print('MovieRepository: Error fetching trending movies: $e');
    }

    return [];
  }

  Future<List<MovieModel>> getPopularMovies() async {
    try {
      final response = await _movieService.getPopularMovies();
print('POPULAR RAW: $response');
print('POPULAR TYPE: ${response.runtimeType}');

      if (response != null && response['success'] == true) {
        final List<dynamic> list =
            response['data']?['results'] ?? [];

        return list
            .map((json) => MovieModel.fromJson(json))
            .toList();
      }
    } catch (e) {
      print('MovieRepository: Error fetching popular movies: $e');
    }

    return [];
  }

  Future<List<MovieModel>> searchMovies(String query) async {
    if (query.trim().isEmpty) return [];

    try {
      final response = await _movieService.searchMovies(query);

      if (response != null && response['success'] == true) {
        final List<dynamic> list =
            response['data']?['results'] ?? [];

        return list
            .map((json) => MovieModel.fromJson(json))
            .toList();
      }
    } catch (e) {
      print('MovieRepository: Error searching movies: $e');
    }

    return [];
  }

  Future<MovieModel?> getMovieDetail(int id) async {
    try {
      final response = await _movieService.getMovieDetail(id);
      if (response != null && response['success'] == true) {
        final movieData = response['data'];
        if (movieData != null) {
          return MovieModel.fromJson(movieData);
        }
      }
    } catch (e) {
      print('MovieRepository: Error fetching movie detail for $id: $e');
    }
    return null;
  }
}