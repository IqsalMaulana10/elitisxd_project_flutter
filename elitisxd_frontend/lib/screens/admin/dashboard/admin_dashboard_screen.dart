import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../constants/colors.dart';
import '../../../constants/spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../providers/admin_provider.dart';
import '../../../routes/app_routes.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminProvider>().fetchDashboardStats();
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
        title: Text('Dashboard Admin', style: AppTypography.heading2),
      ),
      body: SafeArea(
        child: Consumer<AdminProvider>(
          builder: (context, admin, _) {
            if (admin.isLoading && admin.stats['users_count'] == 0) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            final stats = admin.stats;

            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () => admin.fetchDashboardStats(),
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  Text('Ringkasan Statistik', style: AppTypography.heading2),
                  const SizedBox(height: AppSpacing.md),

                  // ─── Stat Cards Grid ─────────────────────────────
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.3,
                    children: [
                      _buildStatCard(
                        icon: Icons.people_rounded,
                        color: Colors.blue,
                        value: stats['users_count']?.toString() ?? '0',
                        label: 'Total Pengguna',
                      ),
                      _buildStatCard(
                        icon: Icons.rate_review_rounded,
                        color: AppColors.accent,
                        value: stats['reviews_count']?.toString() ?? '0',
                        label: 'Total Ulasan',
                      ),
                      _buildStatCard(
                        icon: Icons.view_carousel_rounded,
                        color: AppColors.primary,
                        value: stats['banners_count']?.toString() ?? '0',
                        label: 'Total Banner',
                      ),
                      _buildStatCard(
                        icon: Icons.movie_rounded,
                        color: Colors.purple,
                        value: stats['movies_count']?.toString() ?? '0',
                        label: 'Film Sinkron',
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  Text('Menu Manajemen', style: AppTypography.heading2),
                  const SizedBox(height: AppSpacing.md),

                  // ─── Admin Menu Options ──────────────────────────
                  _buildMenuTile(
                    icon: Icons.manage_accounts_rounded,
                    title: 'Kelola Pengguna',
                    subtitle: 'Lihat daftar dan hapus akun pengguna',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.adminUsers),
                  ),
                  const SizedBox(height: 10),
                  _buildMenuTile(
                    icon: Icons.photo_library_rounded,
                    title: 'Kelola Banner Promo',
                    subtitle: 'Tambahkan atau hapus banner iklan di home',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.adminBanners),
                  ),
                  const SizedBox(height: 10),
                  _buildMenuTile(
                    icon: Icons.movie_filter_rounded,
                    title: 'Kelola Film Unggulan',
                    subtitle: 'Atur daftar film rekomendasi pilihan admin',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.adminFeaturedMovies),
                  ),
                  const SizedBox(height: 10),
                  _buildMenuTile(
                    icon: Icons.gavel_rounded,
                    title: 'Moderasi Ulasan',
                    subtitle: 'Hapus komentar ulasan yang tidak pantas',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.adminReviews),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required Color color,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppColors.cardRadius),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.surfaceBorder),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: AppColors.surfaceLight,
              radius: 20,
              child: Icon(icon, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textMuted, size: 14),
          ],
        ),
      ),
    );
  }
}
