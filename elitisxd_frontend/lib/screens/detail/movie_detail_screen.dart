import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../models/movie_model.dart';
import '../../models/review_model.dart';
import '../../config/api_config.dart';
import '../../constants/colors.dart';
import '../../constants/spacing.dart';
import '../../theme/app_typography.dart';
import '../../providers/auth_provider.dart';
import '../../providers/favorite_provider.dart';
import '../../providers/watchlist_provider.dart';
import '../../providers/review_provider.dart';

class MovieDetailScreen extends StatefulWidget {
  final MovieModel movie;

  const MovieDetailScreen({
    super.key,
    required this.movie,
  });

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  late MovieModel _movie;
  bool _isInit = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      _movie = widget.movie;
      
      // Fetch movie reviews, favorite lists, and watchlist lists to set status correctly
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<ReviewProvider>().fetchReviewsForMovie(_movie.id);
        context.read<FavoriteProvider>().fetchFavorites();
        context.read<WatchlistProvider>().fetchWatchlist();
      });
      _isInit = false;
    }
  }

  String _getBackdropUrl() {
    if (_movie.backdropPath.isEmpty) return '';
    if (_movie.backdropPath.startsWith('http')) return _movie.backdropPath;
    return '${ApiConfig.tmdbImageBaseUrl}${_movie.backdropPath}';
  }

  String _getPosterUrl() {
    if (_movie.posterPath.isEmpty) return '';
    if (_movie.posterPath.startsWith('http')) return _movie.posterPath;
    return '${ApiConfig.tmdbImageBaseUrl}${_movie.posterPath}';
  }

  @override
  Widget build(BuildContext context) {
    final posterUrl = _getPosterUrl();
    print("================================");
print(_movie.posterPath);
print(posterUrl);
print("================================");
    final backdropUrl = _getBackdropUrl();
    final currentUser = context.select<AuthProvider, int?>((auth) => auth.currentUser?.id);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ─── Collapsing Backdrop ────────────────────────────────
          SliverAppBar(
            expandedHeight: 220.0,
            pinned: true,
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: Container(
              margin: const EdgeInsets.only(left: 12, top: 8, bottom: 8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  backdropUrl.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: backdropUrl,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(color: AppColors.surface),
                          errorWidget: (context, url, error) => Container(color: AppColors.surface),
                        )
                      : Container(color: AppColors.surface),
                  // Gradients overlay
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black,
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ─── Movie Info Block ───────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Poster image
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          width: 100,
                          height: 150,
                          color: AppColors.surface,
                          child: posterUrl.isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl: posterUrl,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => Container(color: AppColors.surface),
                                  errorWidget: (context, url, error) => const Icon(Icons.broken_image_rounded),
                                )
                              : const Icon(Icons.movie_rounded),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      
                      // Details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _movie.title,
                              style: AppTypography.heading1,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Rilis: ${_movie.releaseDate}',
                              style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.star_rounded, color: AppColors.accent, size: 18),
                                const SizedBox(width: 4),
                                Text(
                                  _movie.voteAverage.toStringAsFixed(1),
                                  style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            
                            // Favorites & Watchlist controls
                            Row(
                              children: [
                                _buildFavoriteButton(),
                                const SizedBox(width: 12),
                                _buildWatchlistButton(),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  
                  // Synopsis
                  Text('Sinopsis', style: AppTypography.heading2),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _movie.overview.isNotEmpty ? _movie.overview : 'Tidak ada sinopsis untuk film ini.',
                    style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary, height: 1.4),
                  ),
                  const Divider(color: AppColors.divider, height: 32),

                  // Reviews average & title
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Ulasan Pengguna', style: AppTypography.heading2),
                      Consumer<ReviewProvider>(
                        builder: (context, reviewProv, _) {
                          if (reviewProv.movieReviews.isEmpty) return const SizedBox.shrink();
                          return Row(
                            children: [
                              const Icon(Icons.star_rounded, color: AppColors.accent, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                '${reviewProv.averageRating.toStringAsFixed(1)} (${reviewProv.movieReviews.length})',
                                style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  
                  // Action Review button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                        foregroundColor: AppColors.primary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(color: AppColors.primary, width: 1),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      icon: const Icon(Icons.rate_review_rounded, size: 18),
                      label: const Text('Tulis Ulasan Kamu', style: TextStyle(fontWeight: FontWeight.bold)),
                      onPressed: () => _showReviewDialog(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Reviews List
                  Consumer<ReviewProvider>(
                    builder: (context, reviewProv, _) {
                      if (reviewProv.isLoading) {
                        return const Padding(
                          padding: EdgeInsets.all(AppSpacing.xl),
                          child: Center(
                            child: CircularProgressIndicator(color: AppColors.primary),
                          ),
                        );
                      }

                      if (reviewProv.movieReviews.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                          child: Center(
                            child: Text(
                              'Belum ada ulasan. Jadilah yang pertama memberikan ulasan!',
                              textAlign: TextAlign.center,
                              style: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted),
                            ),
                          ),
                        );
                      }

                      return ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: reviewProv.movieReviews.length,
                        separatorBuilder: (context, index) => const Divider(color: AppColors.divider, height: 24),
                        itemBuilder: (context, index) {
                          final review = reviewProv.movieReviews[index];
                          final isOwnReview = review.userId == currentUser;
                          return _buildReviewTile(review, isOwnReview);
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Favorites & Watchlist Toggle States ──────────────────

  Widget _buildFavoriteButton() {
    return Consumer<FavoriteProvider>(
      builder: (context, favProv, _) {
        final isFav = favProv.isFavorite(_movie.id);
        return InkWell(
          onTap: () {
            if (isFav) {
              favProv.removeFavorite(_movie.id);
            } else {
              favProv.addFavorite(_movie);
            }
          },
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isFav
                  ? AppColors.primary.withValues(alpha: 0.1)
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isFav ? AppColors.primary : AppColors.surfaceBorder,
              ),
            ),
            child: Icon(
              isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: isFav ? AppColors.primary : AppColors.textSecondary,
              size: 20,
            ),
          ),
        );
      },
    );
  }

  Widget _buildWatchlistButton() {
    return Consumer<WatchlistProvider>(
      builder: (context, wlProv, _) {
        final isInWatchlist = wlProv.isInWatchlist(_movie.id);
        return InkWell(
          onTap: () {
            if (isInWatchlist) {
              wlProv.removeWatchlist(_movie.id);
            } else {
              wlProv.addWatchlist(_movie);
            }
          },
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isInWatchlist
                  ? AppColors.primary.withValues(alpha: 0.1)
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isInWatchlist ? AppColors.primary : AppColors.surfaceBorder,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isInWatchlist ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  color: isInWatchlist ? AppColors.primary : AppColors.textSecondary,
                  size: 20,
                ),
                const SizedBox(width: 6),
                Text(
                  isInWatchlist ? 'Watchlist' : 'Tambah Watchlist',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isInWatchlist ? AppColors.primary : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ─── Review Tile Widget ────────────────────────────────────

  Widget _buildReviewTile(ReviewModel review, bool isOwnReview) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.surfaceBorder,
                  radius: 16,
                  child: Text(
                    review.username.isNotEmpty ? review.username[0].toUpperCase() : 'U',
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.username,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      review.createdAt,
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
                    ),
                  ],
                ),
              ],
            ),
            Row(
              children: [
                Row(
                  children: List.generate(
                    5,
                    (i) => Icon(
                      Icons.star_rounded,
                      color: i < review.rating.floor() ? AppColors.accent : AppColors.textMuted.withValues(alpha: 0.3),
                      size: 14,
                    ),
                  ),
                ),
                if (isOwnReview) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.edit_rounded, color: AppColors.textSecondary, size: 16),
                    onPressed: () => _showReviewDialog(existingReview: review),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error, size: 16),
                    onPressed: () => _confirmDeleteReview(review.id),
                  ),
                ],
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          review.reviewContent,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4),
        ),
      ],
    );
  }

  // ─── Review dialog supporting Add & Edit ──────────────────

  void _showReviewDialog({ReviewModel? existingReview}) {
    final isEdit = existingReview != null;
    double rating = isEdit ? existingReview.rating : 5.0;
    final contentController = TextEditingController(text: isEdit ? existingReview.reviewContent : '');

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Text(isEdit ? 'Edit Ulasan Kamu' : 'Tulis Ulasan Baru', style: AppTypography.heading2),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Star selector
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      final starValue = index + 1.0;
                      return GestureDetector(
                        onTap: () {
                          setDialogState(() {
                            rating = starValue;
                          });
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Icon(
                            Icons.star_rounded,
                            color: starValue <= rating ? AppColors.accent : AppColors.textMuted.withValues(alpha: 0.3),
                            size: 32,
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 16),
                  
                  // Text field
                  TextField(
                    controller: contentController,
                    maxLines: 4,
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Tulis komentar kamu di sini...',
                      hintStyle: const TextStyle(color: AppColors.textMuted),
                      filled: true,
                      fillColor: AppColors.surfaceLight,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal', style: TextStyle(color: AppColors.textSecondary)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () async {
                    if (contentController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Komentar tidak boleh kosong'), backgroundColor: AppColors.error),
                      );
                      return;
                    }

                    final reviewProv = context.read<ReviewProvider>();
                    final userId = context.read<AuthProvider>().currentUser?.id;

                    bool success;
                    if (isEdit) {
                      success = await reviewProv.updateReview(
                        reviewId: existingReview.id,
                        rating: rating,
                        reviewContent: contentController.text.trim(),
                        movieId: _movie.id,
                        userId: userId,
                      );
                    } else {
                      success = await reviewProv.addReview(
                        movieId: _movie.id,
                        movieTitle: _movie.title,
                        moviePoster: _movie.posterPath,
                        rating: rating,
                        reviewContent: contentController.text.trim(),
                        userId: userId,
                      );
                    }

                    if (mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(success ? 'Ulasan berhasil disimpan!' : 'Gagal menyimpan ulasan.'),
                          backgroundColor: success ? AppColors.success : AppColors.error,
                        ),
                      );
                    }
                  },
                  child: const Text('Simpan', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ─── Delete Review Confirmation ──────────────────────────

  void _confirmDeleteReview(int reviewId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Hapus Ulasan', style: TextStyle(color: AppColors.textPrimary)),
          content: const Text('Apakah kamu yakin ingin menghapus ulasan ini?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: AppColors.textSecondary)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
              onPressed: () async {
                final userId = context.read<AuthProvider>().currentUser?.id;
                final success = await context.read<ReviewProvider>().deleteReview(
                  reviewId, 
                  movieId: _movie.id,
                  userId: userId,
                );
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(success ? 'Ulasan berhasil dihapus!' : 'Gagal menghapus ulasan.'),
                      backgroundColor: success ? AppColors.success : AppColors.error,
                    ),
                  );
                }
              },
              child: const Text('Hapus', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}
