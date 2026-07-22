import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import '../../constants/colors.dart';
import '../../constants/spacing.dart';
import '../../theme/app_typography.dart';
import '../../providers/movie_provider.dart';
import '../../routes/app_routes.dart';
import '../../widgets/movie/movie_card.dart';
import '../../widgets/common/empty_state.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // ─── Header & Search Input ──────────────────────────
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Cari Film', style: AppTypography.heading1),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _searchController,
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
                    cursorColor: AppColors.primary,
                    textInputAction: TextInputAction.search,
                    onChanged: (val) {
                      context.read<MovieProvider>().searchMovies(val);
                    },
                    decoration: InputDecoration(
                      hintText: 'Cari judul film...',
                      hintStyle: const TextStyle(color: AppColors.textMuted),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: AppColors.textMuted,
                        size: 22,
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(
                                Icons.clear_rounded,
                                color: AppColors.textMuted,
                                size: 20,
                              ),
                              onPressed: () {
                                _searchController.clear();
                                context.read<MovieProvider>().clearSearch();
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppColors.inputRadius),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppColors.inputRadius),
                        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.sm,
                        horizontal: AppSpacing.md,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ─── Search Results ─────────────────────────────────
            Expanded(
              child: Consumer<MovieProvider>(
                builder: (context, movieProv, _) {
                  if (movieProv.isSearching) {
                    return _buildGridShimmer();
                  }

                  if (_searchController.text.isEmpty) {
                    return const EmptyState(
                      icon: Icons.movie_filter_rounded,
                      title: 'Temukan Film Favoritmu',
                      subtitle: 'Ketik judul film di atas untuk mulai mencari ulasan.',
                    );
                  }

                  if (movieProv.searchResults.isEmpty) {
                    return EmptyState(
                      icon: Icons.sentiment_dissatisfied_rounded,
                      title: 'Film Tidak Ditemukan',
                      subtitle: 'Tidak dapat menemukan film "${_searchController.text}".',
                    );
                  }

                  return GridView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.sm,
                    ),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.55,
                    ),
                    itemCount: movieProv.searchResults.length,
                    itemBuilder: (context, index) {
                      final movie = movieProv.searchResults[index];
                      return MovieCard(
                        movie: movie,
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            AppRoutes.movieDetail,
                            arguments: movie,
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGridShimmer() {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 16,
        crossAxisSpacing: 12,
        childAspectRatio: 0.55,
      ),
      itemCount: 9,
      itemBuilder: (context, index) => Shimmer.fromColors(
        baseColor: AppColors.shimmerBase,
        highlightColor: AppColors.shimmerHighlight,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Container(width: 80, height: 14, color: Colors.white),
            const SizedBox(height: 4),
            Container(width: 40, height: 10, color: Colors.white),
          ],
        ),
      ),
    );
  }
}
