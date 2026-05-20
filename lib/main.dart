import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sinergi_flutter/features/auth/providers/auth_provider.dart';

import 'package:sinergi_flutter/features/auth/presentation/page/welcome_screen.dart';
import 'package:sinergi_flutter/features/splash_screen/presentation/page/splash_screen.dart';
import 'package:sinergi_flutter/layouts.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => AuthProvider())],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SINERGI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.white),
      ),

      home: const SplashScreen(),

      routes: {
        '/layouts': (context) => const Layouts(), 
      },
    );
  }
}
