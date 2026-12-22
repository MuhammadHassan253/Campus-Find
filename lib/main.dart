import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';

import 'screens/browse_screen.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';
import 'screens/notifications_screen.dart';
import 'screens/register_screen.dart';
import 'screens/report_item_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';
import 'theme/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await ThemeController.instance.load();
    runApp(const CampusFindApp());
  } catch (_) {
    runApp(const MaterialApp(debugShowCheckedModeBanner: false,
      home: Scaffold(body: Center(child: Padding(padding: EdgeInsets.all(24),
        child: Text('Firebase could not initialize. Check your internet and existing firebase_options.dart configuration, then restart CampusFind.', textAlign: TextAlign.center))))));
  }
}

class CampusFindApp extends StatelessWidget {
  const CampusFindApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeController.instance,
      builder: (context, _) {
        return MaterialApp(
          title: 'CampusFind',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(Brightness.light),
          darkTheme: buildAppTheme(Brightness.dark),
          themeMode: ThemeController.instance.mode,
          initialRoute: AppRoutes.splash,
          routes: {
            AppRoutes.splash: (_) => const SplashScreen(),
            AppRoutes.login: (_) => const LoginScreen(),
            AppRoutes.register: (_) => const RegisterScreen(),
            AppRoutes.home: (_) => _protected(const MainShell()),
            AppRoutes.reportLost: (_) => _protected(const ReportItemScreen(isLost: true)),
            AppRoutes.reportFound: (_) => _protected(const ReportItemScreen(isLost: false)),
            AppRoutes.browse: (_) => _protected(const BrowseScreen()),
            AppRoutes.notifications: (_) => _protected(const NotificationsScreen()),
          },
        );
      },
    );
  }
}

Widget _protected(Widget screen) =>
    FirebaseAuth.instance.currentUser == null ? const LoginScreen() : screen;

class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';
  static const home = '/home';
  static const reportLost = '/report-lost';
  static const reportFound = '/report-found';
  static const browse = '/browse';
  static const notifications = '/notifications';
}
