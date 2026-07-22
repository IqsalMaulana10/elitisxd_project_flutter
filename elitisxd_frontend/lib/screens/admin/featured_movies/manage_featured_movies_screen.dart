import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../constants/colors.dart';
import '../../../constants/spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../providers/movie_provider.dart';
import '../../../widgets/common/empty_state.dart';

class ManageFeaturedMoviesScreen extends StatefulWidget {
  const ManageFeaturedMoviesScreen({super.key});

  @override
  State<ManageFeaturedMoviesScreen> createState() => _ManageFeaturedMoviesScreenState();
}

class _ManageFeaturedMoviesScreenState extends State<ManageFeaturedMoviesScreen> {
  // Set simulasi lokal untuk menyimpan ID film unggulan
  final Set<int> _featuredMovieIds = {550, 24428, 299534}; // Default IDs

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MovieProvider>().fetchPopularMovies();
    });
  }

  void _toggleFeatured(int movieId, String title) {
    setState(() {
      if (_featuredMovieIds.contains(movieId)) {
        _featuredMovieIds.remove(movieId);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Film "$title" dihapus dari daftar unggulan'),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 1),
          ),
        );
      } else {
        _featuredMovieIds.add(movieId);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Film "$title" ditambahkan ke daftar unggulan'),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 1),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Kelola Film Unggulan', style: AppTypography.heading2),
      ),
      body: SafeArea(
        child: Consumer<MovieProvider>(
          builder: (context, movieProv, _) {
            if (movieProv.isLoading && movieProv.popularMovies.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            if (movieProv.popularMovies.isEmpty) {
              return const EmptyState(
                icon: Icons.movie_outlined,
                title: 'Tidak Ada Film',
                subtitle: 'Daftar film terpopuler kosong.',
              );
            }

            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () => movieProv.fetchPopularMovies(),
              child: ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemCount: movieProv.popularMovies.length,
                separatorBuilder: (context, index) => const Divider(color: AppColors.divider, height: 24),
                itemBuilder: (context, index) {
                  final movie = movieProv.popularMovies[index];
                  final isFeatured = _featuredMovieIds.contains(movie.id);

                  return Row(
                    children: [
                      // Thumbnail
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          width: 45,
                          height: 64,
                          color: AppColors.surface,
                          child: movie.posterPath.isNotEmpty
                              ? Image.network(
                                  movie.posterPath.startsWith('http')
                                      ? movie.posterPath
                                      : 'https://image.tmdb.org/t/p/w200${movie.posterPath}',
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(Icons.broken_image_rounded, size: 20),
                                )
                              : const Icon(Icons.movie_rounded, size: 20),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              movie.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Rilis: ${movie.releaseDate}',
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          isFeatured ? Icons.star_rounded : Icons.star_border_rounded,
                          color: isFeatured ? AppColors.accent : AppColors.textMuted,
                          size: 24,
                        ),
                        onPressed: () => _toggleFeatured(movie.id, movie.title),
                      ),
                    ],
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
