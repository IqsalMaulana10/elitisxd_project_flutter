import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/colors.dart';
import '../../constants/spacing.dart';
import '../../theme/app_typography.dart';
import '../../providers/favorite_provider.dart';
import '../../models/movie_model.dart';
import '../../widgets/movie/movie_card.dart';
import '../../widgets/common/empty_state.dart';
import '../../routes/app_routes.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FavoriteProvider>().fetchFavorites();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Header ──────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text('Favorit Saya', style: AppTypography.heading1),
            ),

            // ─── Favorites Grid ──────────────────────────────────
            Expanded(
              child: Consumer<FavoriteProvider>(
                builder: (context, favProv, _) {
                  if (favProv.isLoading && favProv.favorites.isEmpty) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppColors.primary),
                    );
                  }

                  if (favProv.favorites.isEmpty) {
                    return const EmptyState(
                      icon: Icons.favorite_border_rounded,
                      title: 'Belum Ada Film Favorit',
                      subtitle: 'Ketuk ikon hati pada halaman detail film untuk memasukkannya ke sini.',
                    );
                  }

                  return GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.55,
                    ),
                    itemCount: favProv.favorites.length,
                    itemBuilder: (context, index) {
                      final fav = favProv.favorites[index];
                      final movie = fav.movie;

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
}
