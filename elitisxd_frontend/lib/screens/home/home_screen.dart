import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../constants/colors.dart';
import '../../constants/spacing.dart';
import '../../theme/app_typography.dart';
import '../../providers/movie_provider.dart';
import '../../providers/banner_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/user_model.dart';
import '../../routes/app_routes.dart';
import '../../widgets/movie/movie_card.dart';
import '../../widgets/common/section_title.dart';
import '../../widgets/home_banner_carousel.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _headerController;
  late Animation<double> _headerOpacity;
  late Animation<Offset> _headerOffset;

  @override
  void initState() {
    super.initState();
    _headerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );

    _headerOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _headerController,
        curve: Curves.easeOutCubic,
      ),
    );

    _headerOffset = Tween<Offset>(
      begin: const Offset(0.0, 10.0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _headerController,
        curve: Curves.easeOutCubic,
      ),
    );

    _headerController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MovieProvider>().fetchTrendingMovies();
      context.read<MovieProvider>().fetchPopularMovies();
      context.read<BannerProvider>().fetchBanners();
    });
  }

  @override
  void dispose() {
    _headerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: AppColors.surface,
          onRefresh: () async {
            await Future.wait([
              context.read<MovieProvider>().fetchTrendingMovies(),
              context.read<MovieProvider>().fetchPopularMovies(),
              context.read<BannerProvider>().refreshBanners(),
            ]);
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // ─── Header ──────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(
                    left: 24,
                    right: 24,
                    top: 24,
                    bottom: 18,
                  ),
                  child: AnimatedBuilder(
                    animation: _headerController,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: _headerOffset.value,
                        child: Opacity(
                          opacity: _headerOpacity.value,
                          child: child,
                        ),
                      );
                    },
                    child: SizedBox(
                      width: double.infinity,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ShaderMask(
                                shaderCallback: (bounds) => const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0xFFA7F3A0), // Top
                                    Color.fromARGB(255, 25, 189, 85), // Middle
                                    Color.fromARGB(255, 22, 163, 45), // Bottom
                                  ],
                                ).createShader(bounds),
                                child: Text(
                                  'ELITISXD',
                                  style: GoogleFonts.poppins(
                                    fontSize: 32,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.5,
                                    color: Colors.white,
                                    shadows: [
                                      Shadow(
                                        color: const Color(0xFF16A34A).withValues(alpha: 0.12),
                                        blurRadius: 12,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              // Subtitle
                              Text(
                                'Your Movie Universe',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400,
                                  letterSpacing: 1.2,
                                  color: Colors.white.withValues(alpha: 0.65),
                                ),
                              ),
                            ],
                          ),
                          AnimatingSearchButton(
                            onTap: () {
                              // Navigate to Search Tab (tab index 1)
                              Navigator.pushReplacementNamed(
                                context,
                                AppRoutes.search,
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // ─── Banners Carousel ────────────────────────────────
              const SliverToBoxAdapter(
                child: HomeBannerCarousel(),
              ),

              // ─── Trending Movies ─────────────────────────────────
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppSpacing.lg),
                    const SectionTitle(
                      title: 'Trending Minggu Ini',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Consumer<MovieProvider>(
                      builder: (context, movieProv, _) {
                        if (movieProv.isLoading &&
                            movieProv.trendingMovies.isEmpty) {
                          return _buildHorizontalShimmer();
                        }
                        if (movieProv.trendingMovies.isEmpty) {
                          return _buildEmptyList();
                        }
                        return SizedBox(
                          height: 460,
                          child: GridView.builder(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                            ),
                            scrollDirection: Axis.horizontal,
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 14,
                              crossAxisSpacing: 14,
                              childAspectRatio: 1.62,
                            ),
                            itemCount: movieProv.trendingMovies.length,
                            itemBuilder: (context, index) {
                              final movie = movieProv.trendingMovies[index];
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
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              // ─── Popular Movies ──────────────────────────────────
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppSpacing.lg),
                    const SectionTitle(
                      title: 'Film Terpopuler',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Consumer<MovieProvider>(
                      builder: (context, movieProv, _) {
                        if (movieProv.isLoading &&
                            movieProv.popularMovies.isEmpty) {
                          return _buildHorizontalShimmer();
                        }
                        if (movieProv.popularMovies.isEmpty) {
                          return _buildEmptyList();
                        }
                        return SizedBox(
                          height: 460,
                          child: GridView.builder(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                            ),
                            scrollDirection: Axis.horizontal,
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 14,
                              crossAxisSpacing: 14,
                              childAspectRatio: 1.62,
                            ),
                            itemCount: movieProv.popularMovies.length,
                            itemBuilder: (context, index) {
                              final movie = movieProv.popularMovies[index];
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
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.xl),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Shimmers and Placeholders ─────────────────────────────

  Widget _buildHorizontalShimmer() {
    return SizedBox(
      height: 460,
      child: GridView.builder(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        scrollDirection: Axis.horizontal,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 1.62,
        ),
        itemCount: 10,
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
              Container(
                width: 90,
                height: 14,
                color: Colors.white,
              ),
              const SizedBox(height: 4),
              Container(
                width: 60,
                height: 10,
                color: Colors.white,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyList() {
    return Container(
      height: 150,
      alignment: Alignment.center,
      child: Text(
        'Tidak ada film yang tersedia saat ini.',
        style: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted),
      ),
    );
  }
}

class EmeraldAccentPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF27E66A).withValues(alpha: 0.20)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15.0);

    final path = Path();
    path.moveTo(-10, 40);
    path.quadraticBezierTo(20, 10, 80, -10);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class AnimatingSearchButton extends StatefulWidget {
  final VoidCallback onTap;
  const AnimatingSearchButton({super.key, required this.onTap});

  @override
  State<AnimatingSearchButton> createState() => _AnimatingSearchButtonState();
}

class _AnimatingSearchButtonState extends State<AnimatingSearchButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _isPressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeInOut,
        child: AnimatedOpacity(
          opacity: _isPressed ? 0.7 : 1.0,
          duration: const Duration(milliseconds: 150),
          child: const Icon(
            Icons.search_rounded,
            color: Color(0xFFEAEAEA),
            size: 28,
          ),
        ),
      ),
    );
  }
}
