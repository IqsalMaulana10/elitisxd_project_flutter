import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/colors.dart';
import '../../constants/spacing.dart';
import '../../theme/app_typography.dart';
import '../../providers/auth_provider.dart';
import '../../providers/review_provider.dart';
import '../../providers/favorite_provider.dart';
import '../../providers/watchlist_provider.dart';
import '../../routes/app_routes.dart';
import '../../models/review_model.dart';
import '../../widgets/movie/movie_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthProvider>().currentUser?.id;
      if (userId != null) {
        context.read<ReviewProvider>().fetchReviewsForUser(userId);
      }
      context.read<FavoriteProvider>().fetchFavorites();
      context.read<WatchlistProvider>().fetchWatchlist();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    final isAdmin = auth.isAdmin;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ─── Avatar ──────────────────────────────────────────
              (() {
                final avatar = user?.avatar;
                final hasAvatar = avatar != null && avatar.trim().isNotEmpty;
                return Center(
                  child: CircleAvatar(
                    radius: 46,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    backgroundImage: hasAvatar ? NetworkImage(avatar) : null,
                    child: !hasAvatar
                        ? Text(
                            (user?.name?.isNotEmpty == true
                                    ? user!.name![0]
                                    : (user?.username.isNotEmpty == true ? user!.username[0] : 'U'))
                                .toUpperCase(),
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          )
                        : null,
                  ),
                );
              })(),
              const SizedBox(height: AppSpacing.md),

              // ─── User Info ───────────────────────────────────────
              Center(
                child: Column(
                  children: [
                    Text(
                      user?.name?.isNotEmpty == true ? user!.name! : (user?.username ?? 'Username'),
                      style: AppTypography.heading1,
                      textAlign: TextAlign.center,
                    ),
                    if (user?.username != null && user!.username.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        '@${user.username}',
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      user?.email ?? 'email@example.com',
                      style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // ─── Statistics ──────────────────────────────────────
              Consumer3<FavoriteProvider, WatchlistProvider, ReviewProvider>(
                builder: (context, favProv, watchProv, reviewProv, _) {
                  return Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          value: favProv.favorites.length.toString(),
                          label: 'Favorit',
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: _buildStatCard(
                          value: watchProv.watchlist.length.toString(),
                          label: 'Watchlist',
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: _buildStatCard(
                          value: reviewProv.userReviews.length.toString(),
                          label: 'Ulasan',
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.xl),

              // ─── Favorite Movies Section ──────────────────────────
              Text('Film Favorit Kamu', style: AppTypography.heading2),
              const SizedBox(height: AppSpacing.md),
              Consumer<FavoriteProvider>(
                builder: (context, favProv, _) {
                  if (favProv.isLoading && favProv.favorites.isEmpty) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppColors.primary),
                    );
                  }
                  
                  if (favProv.favorites.isEmpty) {
                    return Text(
                      'Belum ada film favorit.',
                      style: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted),
                    );
                  }

                  final topFavorites = favProv.favorites.take(3).toList();
                  
                  return SizedBox(
                    height: 220,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: topFavorites.length,
                      itemBuilder: (context, index) {
                        final movie = topFavorites[index].movie;
                        return Container(
                          width: 130,
                          margin: const EdgeInsets.only(right: 14),
                          child: MovieCard(
                            movie: movie,
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                AppRoutes.movieDetail,
                                arguments: movie,
                              );
                            },
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
              const Divider(color: AppColors.divider, height: 32),

              // User reviews can now be accessed via the "Ulasan Saya" menu tile below.

              // ─── Settings Menu ───────────────────────────────────
              Text('Pengaturan Akun', style: AppTypography.heading2),
              const SizedBox(height: AppSpacing.md),
              
              _buildMenuTile(
                icon: Icons.edit_rounded,
                title: 'Edit Profil',
                onTap: () => Navigator.pushNamed(context, AppRoutes.editProfile),
              ),
              const SizedBox(height: 8),
              _buildMenuTile(
                icon: Icons.rate_review_rounded,
                title: 'Ulasan Saya',
                onTap: () => Navigator.pushNamed(context, AppRoutes.myReview),
              ),
              const SizedBox(height: 8),
              _buildMenuTile(
                icon: Icons.bookmark_rounded,
                title: 'Daftar Tontonan',
                onTap: () => Navigator.pushNamed(context, AppRoutes.watchlist),
              ),
              const SizedBox(height: 8),
              _buildMenuTile(
                icon: Icons.info_rounded,
                title: 'Tentang Elitisxd',
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      backgroundColor: AppColors.surface,
                      title: Text('Elitisxd', style: AppTypography.heading2),
                      content: Text(
                        'Aplikasi discovery, koleksi, dan ulasan film.',
                        style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Tutup', style: TextStyle(color: AppColors.primary)),
                        ),
                      ],
                    ),
                  );
                },
              ),
              if (isAdmin) ...[
                const SizedBox(height: 8),
                _buildMenuTile(
                  icon: Icons.admin_panel_settings_rounded,
                  title: 'Dashboard Admin',
                  onTap: () => Navigator.pushNamed(context, AppRoutes.adminDashboard),
                ),
              ],
              
              const SizedBox(height: AppSpacing.xl),

              // ─── Logout Button ───────────────────────────────────
              _buildLogoutButton(
                onTap: () {
                  auth.logout();
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.login,
                    (route) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({required String value, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textMuted, size: 14),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoutButton({required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.logout_rounded, color: AppColors.error, size: 20),
            const SizedBox(width: 8),
            const Text(
              'Keluar Akun',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.error,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
