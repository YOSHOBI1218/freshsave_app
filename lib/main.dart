import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'auth/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const FreshSaveApp());
}

class FreshSaveApp extends StatelessWidget {
  const FreshSaveApp({super.key});

  @override
  Widget build(BuildContext context) {
    const Color leafGreen = Color(0xFF2E7D32);
    const Color warmOrange = Color(0xFFFF8A3D);

    return MaterialApp(
      title: 'FreshSave',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: leafGreen,
          secondary: warmOrange,
        ),
        navigationBarTheme: const NavigationBarThemeData(
          indicatorColor: Color(0x332E7D32),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}
