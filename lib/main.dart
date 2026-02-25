import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'data/local/hive_boxes.dart';
import 'presentation/pages/home/home_page.dart';
import 'presentation/pages/history/history_page.dart';
import 'presentation/pages/settings/settings_page.dart';
import 'presentation/pages/reference/reference_page.dart';
import 'presentation/pages/calibration/calibration_page.dart';

// Theme mode provider
final themeModeProvider = StateProvider<ThemeMode>((ref) {
  final isDarkMode = HiveBoxes.settings.get('darkMode', defaultValue: true);
  AppColors.isDarkMode = isDarkMode;
  return isDarkMode ? ThemeMode.dark : ThemeMode.light;
});

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveBoxes.init();
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: '光度计',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      initialRoute: '/',
      onGenerateRoute: (settings) {
        return PageRouteBuilder(
          settings: settings,
          pageBuilder: (context, animation, secondaryAnimation) {
            return _getPage(settings.name);
          },
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(1.0, 0.0);
            const end = Offset.zero;
            const curve = Curves.easeInOutCubic;

            var tween = Tween(begin: begin, end: end).chain(
              CurveTween(curve: curve),
            );

            return SlideTransition(
              position: animation.drive(tween),
              child: FadeTransition(
                opacity: animation,
                child: child,
              ),
            );
          },
          transitionDuration: const Duration(milliseconds: 300),
          reverseTransitionDuration: const Duration(milliseconds: 250),
        );
      },
    );
  }

  Widget _getPage(String? routeName) {
    switch (routeName) {
      case '/':
        return const HomePage();
      case '/history':
        return const HistoryPage();
      case '/settings':
        return const SettingsPage();
      case '/reference':
        return const ReferencePage();
      case '/calibration':
        return const CalibrationPage();
      default:
        return const HomePage();
    }
  }
}
