import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../constants/colors.dart';
import '../home/home_screen.dart';
import '../search/search_screen.dart';
import '../favorite/favorite_screen.dart';
import '../watchlist/watchlist_screen.dart';
import '../profile/profile_screen.dart';

/// MainShell wraps the 5 main pages with a persistent Bottom Navigation Bar.
class MainShell extends StatefulWidget {
  final int initialIndex;

  const MainShell({super.key, this.initialIndex = 0});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _currentIndex;

  final List<Widget> _pages = const [
    HomeScreen(),
    SearchScreen(),
    FavoriteScreen(),
    WatchlistScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  @override
  void didUpdateWidget(covariant MainShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialIndex != widget.initialIndex) {
      setState(() {
        _currentIndex = widget.initialIndex;
      });
    }
  }

  Widget _buildActiveIcon(IconData iconData) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF22C55E),
            Color(0xFF16A34A),
            Color(0xFF15803D),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Transform.scale(
        scale: 1.08,
        child: Icon(iconData, size: 22, color: Colors.white),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.18),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              height: 68,
              decoration: BoxDecoration(
                color: const Color.fromRGBO(22, 22, 22, 0.72),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.05),
                  width: 1,
                ),
              ),
              child: Theme(
                data: Theme.of(context).copyWith(
                  canvasColor: Colors.transparent,
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                ),
                child: BottomNavigationBar(
                  currentIndex: _currentIndex,
                  onTap: (index) {
                    setState(() {
                      _currentIndex = index;
                    });
                  },
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  type: BottomNavigationBarType.fixed,
                  selectedItemColor: Colors.white,
                  unselectedItemColor: const Color(0xFFA8A8A8),
                  selectedLabelStyle: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                  unselectedLabelStyle: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF909090),
                  ),
                  items: [
                    BottomNavigationBarItem(
                      icon: const Icon(Icons.home_outlined, size: 22),
                      activeIcon: _buildActiveIcon(Icons.home_rounded),
                      label: 'Beranda',
                    ),
                    BottomNavigationBarItem(
                      icon: const Icon(Icons.search_outlined, size: 22),
                      activeIcon: _buildActiveIcon(Icons.search_rounded),
                      label: 'Cari',
                    ),
                    BottomNavigationBarItem(
                      icon: const Icon(Icons.favorite_outline_rounded, size: 22),
                      activeIcon: _buildActiveIcon(Icons.favorite_rounded),
                      label: 'Favorit',
                    ),
                    BottomNavigationBarItem(
                      icon: const Icon(Icons.bookmark_outline_rounded, size: 22),
                      activeIcon: _buildActiveIcon(Icons.bookmark_rounded),
                      label: 'Watchlist',
                    ),
                    BottomNavigationBarItem(
                      icon: const Icon(Icons.person_outline_rounded, size: 22),
                      activeIcon: _buildActiveIcon(Icons.person_rounded),
                      label: 'Profil',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
