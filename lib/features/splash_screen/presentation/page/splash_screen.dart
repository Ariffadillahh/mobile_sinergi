import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart'; // <-- Jangan lupa import provider

import 'package:sinergi_flutter/core/widgets/ornament_background.dart';
import 'package:sinergi_flutter/features/auth/presentation/page/welcome_screen.dart';
// Sesuaikan import ini dengan lokasi AuthProvider kamu
import 'package:sinergi_flutter/features/auth/providers/auth_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthAndNavigate(); // Panggil fungsi pengecekan di sini
  }

  void _checkAuthAndNavigate() async {
    // 1. Jalankan timer 3 detik
    final delayFuture = Future.delayed(const Duration(seconds: 3));

    // 2. Jalankan fungsi cek token dari AuthProvider
    // Gunakan context.read karena kita memanggilnya di luar fungsi build()
    final authProvider = context.read<AuthProvider>();
    final checkTokenFuture = authProvider.checkLoginStatus();

    // 3. Tunggu KEDUA proses di atas selesai (timer habis & token selesai dicek)
    final results = await Future.wait([delayFuture, checkTokenFuture]);

    // Ambil hasil kembalian dari checkTokenFuture (true/false)
    final bool isLoggedIn = results[1] as bool;

    // 4. Lakukan Navigasi
    if (mounted) {
      if (isLoggedIn) {
        // Jika token ADA -> Langsung masuk ke aplikasi (misal: halaman Layouts)
        // Gunakan pushReplacementNamed atau MaterialPageRoute sesuai setup routing-mu
        Navigator.pushReplacementNamed(context, '/layouts');
      } else {
        // Jika token TIDAK ADA -> Lempar ke Welcome Screen / Login
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const WelcomeScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: OrnamentBackground(
        child: Center(
          child: SvgPicture.asset("assets/svgs/logo.svg", width: 120),
        ),
      ),
    );
  }
}
