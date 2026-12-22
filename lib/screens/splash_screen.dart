import 'package:flutter/material.dart';

import '../main.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _route();
  }

  Future<void> _route() async {
    final user = await AuthService.instance.authChanges.first;
    await Future<void>.delayed(const Duration(milliseconds: 750));
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, user == null ? AppRoutes.login : AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [p.bg, p.splashEnd],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const BrandMark(),
            const SizedBox(height: 8),
            Text(
              'CampusFind',
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w900,
                color: p.brand,
              ),
            ),
            Text(
              'Lost & Found at Your Campus',
              style: TextStyle(fontSize: 13, color: p.muted),
            ),
            const SizedBox(height: 46),
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(strokeWidth: 3),
            ),
            const SizedBox(height: 10),
            const SmallText('Finding your campus community…'),
          ],
        ),
      ),
    );
  }
}
