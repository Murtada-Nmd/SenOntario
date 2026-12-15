import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'controllers/auth_controller.dart';
import 'utils/app_theme.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialisation de SQLite sur Windows
  if (Platform.isWindows || Platform.isLinux) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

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
