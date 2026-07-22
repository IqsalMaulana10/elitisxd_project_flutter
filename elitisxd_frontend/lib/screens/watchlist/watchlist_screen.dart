import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/colors.dart';
import '../../constants/spacing.dart';
import '../../theme/app_typography.dart';
import '../../providers/watchlist_provider.dart';
import '../../models/movie_model.dart';
import '../../widgets/movie/movie_card.dart';
import '../../widgets/common/empty_state.dart';
import '../../routes/app_routes.dart';

class WatchlistScreen extends StatefulWidget {
  const WatchlistScreen({super.key});

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WatchlistProvider>().fetchWatchlist();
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
              child: Text('Daftar Tontonan', style: AppTypography.heading1),
            ),

            // ─── Watchlist Grid ──────────────────────────────────
            Expanded(
              child: Consumer<WatchlistProvider>(
                builder: (context, wlProv, _) {
                  if (wlProv.isLoading && wlProv.watchlist.isEmpty) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppColors.primary),
                    );
                  }

                  if (wlProv.watchlist.isEmpty) {
                    return const EmptyState(
                      icon: Icons.bookmark_border_rounded,
                      title: 'Watchlist Kosong',
                      subtitle: 'Ketuk tombol Bookmark pada halaman detail film untuk menyimpannya di sini.',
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
                    itemCount: wlProv.watchlist.length,
                    itemBuilder: (context, index) {
                      final item = wlProv.watchlist[index];
                      final movie = item.movie;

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
