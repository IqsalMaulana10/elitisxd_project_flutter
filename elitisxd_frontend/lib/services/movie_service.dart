import '../core/network/api_client.dart';

/// Service class handling network request calls to Movie endpoints.
class MovieService {
  final ApiClient _apiClient;

  MovieService(this._apiClient);

  Future<dynamic> getTrendingMovies() async {
    return await _apiClient.get('/api/movie/trending');
  }

  Future<dynamic> getPopularMovies() async {
    return await _apiClient.get('/api/movie/popular');
  }

  Future<dynamic> searchMovies(String query) async {
    return await _apiClient.get('/api/movie/search?query=${Uri.encodeComponent(query)}');
  }

  Future<dynamic> getMovieDetail(int id) async {
    return await _apiClient.get('/api/movie/detail?id=$id');
  }
}
