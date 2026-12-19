import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/auth_controller.dart';
import 'services/sqlite_platform_native.dart'
    if (dart.library.js_interop) 'services/sqlite_platform_web.dart'
    as sqlite_platform;
import 'utils/app_theme.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialise SQLite avant toute lecture de la session locale.
  sqlite_platform.initializeSqlite();

  final controller = AuthController();

  try {
    await controller.restoreSession();
  } catch (error) {
    debugPrint('Session restoration error: $error');
  }

  runApp(SenOntarioApp(controller: controller));
}

class SenOntarioApp extends StatelessWidget {
  final AuthController? controller;

  const SenOntarioApp({super.key, this.controller});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => controller ?? AuthController(),
      child: MaterialApp(
        title: 'SenOntario',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: controller?.isAuthenticated == true ? '/home' : '/login',
        routes: {
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/home': (context) => const HomeScreen(),
        },
      ),
    );
  }
}
