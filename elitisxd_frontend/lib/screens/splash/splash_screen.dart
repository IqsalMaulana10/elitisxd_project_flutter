import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../constants/colors.dart';
import '../../routes/app_routes.dart';
import '../../providers/auth_provider.dart';

/// Splash Screen — tampilan awal aplikasi.
/// Menampilkan logo + tagline dengan animasi premium & cinematic,
/// lalu otomatis pindah ke Login/Dashboard setelah 3.0 detik.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  late Animation<double> _bgGlowOpacity;
  late Animation<double> _logoOpacity;
  late Animation<double> _logoScale;
  late Animation<double> _logoTranslateY;
  late Animation<double> _subtitleOpacity;
  late Animation<double> _subtitleTranslateY;
  late Animation<double> _loadingOpacity;
  late Animation<double> _screenOpacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );

    // 300 ms: A soft green glow slowly appears behind the logo
    _bgGlowOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.10, 0.333, curve: Curves.easeOut),
      ),
    );

    // 700 ms: Logo fades in
    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.233, 0.367, curve: Curves.easeIn),
      ),
    );

    // 700 ms: Logo scales from 0.75 -> 1.0 using Curves.easeOutCubic
    _logoScale = Tween<double>(begin: 0.75, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.233, 0.40, curve: Curves.easeOutCubic),
      ),
    );

    // 1300 ms: Logo gently floats upward about 6 px (no bounce)
    _logoTranslateY = Tween<double>(begin: 0.0, end: -6.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.433, 0.567, curve: Curves.easeInOut),
      ),
    );

    // 1600 ms: Subtitle appears (Fade + Slide animation)
    _subtitleOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.533, 0.667, curve: Curves.easeOut),
      ),
    );

    _subtitleTranslateY = Tween<double>(begin: 10.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.533, 0.667, curve: Curves.easeOut),
      ),
    );

    // 2200 ms: A thin horizontal glowing loading line appears
    _loadingOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.733, 0.833, curve: Curves.easeIn),
      ),
    );

    // 2800 ms: Everything fades away smoothly
    _screenOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.933, 1.0, curve: Curves.easeOut),
      ),
    );

    _controller.forward();
    _navigateToNextScreen();
  }

  Future<void> _navigateToNextScreen() async {
    // Cek status login di background
    final authProvider = context.read<AuthProvider>();
    final isLoggedIn = await authProvider.checkLoginStatus();

    await Future.delayed(const Duration(milliseconds: 3000));

    if (mounted) {
      if (isLoggedIn) {
        final route = authProvider.isAdmin
            ? AppRoutes.adminDashboard
            : AppRoutes.home;
        Navigator.of(context).pushReplacementNamed(route);
      } else {
        Navigator.of(context).pushReplacementNamed(AppRoutes.login);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return FadeTransition(
            opacity: _screenOpacity,
            child: Stack(
              children: [
                // Soft green radial glow behind the logo
                FadeTransition(
                  opacity: _bgGlowOpacity,
                  child: Center(
                    child: Container(
                      width: 320,
                      height: 320,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppColors.primary.withValues(alpha: 0.08),
                            AppColors.primary.withValues(alpha: 0.02),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Animated Content (Logo + Subtitle + Loader)
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Logo Translation & Scale
                      Transform.translate(
                        offset: Offset(0, _logoTranslateY.value),
                        child: ScaleTransition(
                          scale: _logoScale,
                          child: FadeTransition(
                            opacity: _logoOpacity,
                            child: Image.asset(
                              'assets/images/blacklogo.png',
                              width: 130,
                              height: 130,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),

                      // Subtitle ONLY (No "Elitisxd" word)
                      Transform.translate(
                        offset: Offset(0, _subtitleTranslateY.value),
                        child: FadeTransition(
                          opacity: _subtitleOpacity,
                          child: Column(
                            children: [
                              const SizedBox(height: 24),
                              Text(
                                'Ngaku elitis ya rating disini',
                                style: GoogleFonts.poppins(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white.withValues(alpha: 0.70),
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 48),

                      // Thin glowing green rounded horizontal loading bar
                      FadeTransition(
                        opacity: _loadingOpacity,
                        child: Container(
                          width: 150,
                          height: 3,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(1.5),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.3),
                                blurRadius: 6,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(1.5),
                            child: const LinearProgressIndicator(
                              color: AppColors.primary,
                              backgroundColor: Colors.transparent,
                              minHeight: 3,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
