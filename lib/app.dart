import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'features/settings/providers/settings_provider.dart';
import 'features/splash/splash_screen.dart';
import 'features/onboarding/permission_screen.dart';
import 'features/home/home_screen.dart';
import 'features/gallery/gallery_screen.dart';
import 'features/whatsapp/whatsapp_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/preview/preview_screen.dart';
import 'shared/widgets/bottom_nav_bar.dart';

class KlipNestApp extends ConsumerWidget {
  const KlipNestApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'KlipNest',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      initialRoute: '/',
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/':
            return MaterialPageRoute(builder: (_) => const SplashScreen());
          case '/permissions':
            return MaterialPageRoute(builder: (_) => const PermissionScreen());
          case '/home':
            return MaterialPageRoute(builder: (_) => const MainShell());
          case '/preview':
            final path = settings.arguments as String? ?? '';
            return MaterialPageRoute(
              builder: (_) => PreviewScreen(filePath: path),
            );
          default:
            return MaterialPageRoute(builder: (_) => const MainShell());
        }
      },
    );
  }
}

/// Main shell with bottom navigation
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final _screens = const [
    HomeScreen(),
    GalleryScreen(),
    WhatsAppScreen(),
    SettingsScreen(),
  ];

  /// Allow child screens to switch tabs
  void switchTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          // Go back to Home tab instead of exiting
          setState(() => _currentIndex = 0);
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: _screens,
        ),
        bottomNavigationBar: AppBottomNavBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
        ),
      ),
    );
  }
}
