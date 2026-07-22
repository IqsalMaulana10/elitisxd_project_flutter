import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/movie_provider.dart';
import 'providers/favorite_provider.dart';
import 'providers/watchlist_provider.dart';
import 'providers/review_provider.dart';
import 'providers/profile_provider.dart';
import 'providers/admin_provider.dart';
import 'providers/banner_provider.dart';
import 'routes/route_generator.dart';
import 'routes/app_routes.dart';
import 'theme/app_theme.dart';
import 'widgets/common/gradient_background.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Set status bar style untuk dark theme
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF1E1E1E),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const ElitisxdApp());
}

class ElitisxdApp extends StatelessWidget {
  const ElitisxdApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => MovieProvider()),
        ChangeNotifierProvider(create: (_) => FavoriteProvider()),
        ChangeNotifierProvider(create: (_) => WatchlistProvider()),
        ChangeNotifierProvider(create: (_) => ReviewProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => AdminProvider()),
        ChangeNotifierProvider(create: (_) => BannerProvider()),
      ],
      child: MaterialApp(
        title: 'Elitisxd',
        debugShowCheckedModeBanner: false,

        // Dark theme sebagai default
        theme: AppTheme.dark,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.dark,

        // Routing
        initialRoute: AppRoutes.splash,
        onGenerateRoute: RouteGenerator.generateRoute,
        builder: (context, child) {
          return GradientBackground(child: child ?? const SizedBox.shrink());
        },
      ),
    );
  }
}
