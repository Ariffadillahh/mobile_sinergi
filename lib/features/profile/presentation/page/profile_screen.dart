import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:sinergi_flutter/features/auth/providers/auth_provider.dart';
import 'package:sinergi_flutter/features/auth/presentation/page/welcome_screen.dart';
import 'package:sinergi_flutter/core/theme/app_colors.dart';

class ProfileScreen extends StatelessWidget {
  // 1. Tambahkan parameter callback untuk memanggil perintah buka sidebar dari Layouts
  final VoidCallback onMenuTap;

  const ProfileScreen({Key? key, required this.onMenuTap}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        // 2. Buat icon menu (hamburger) manual
        actions: [
          IconButton(
            icon: const Icon(Icons.menu),
            onPressed: onMenuTap, // Panggil fungsi dari luar saat ditekan
          ),
        ],
      ),
      // endDrawer: Drawer(...) <-- SUDAH DIHAPUS DARI SINI
      body: const Center(child: Text('Konten Halaman Profile Utama')),
    );
  }
}

// --- 3. PISAHKAN DRAWER MENJADI WIDGET TERSENDIRI ---
// Bebas mau dipisah ke file baru, atau ditaruh di paling bawah file ini saja
class ProfileSidebar extends StatelessWidget {
  const ProfileSidebar({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          ListTile(
            title: const Text('Settings'),
            onTap: () => Navigator.pop(context),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              'Logout',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
            onTap: () async {
              _showLogoutDialog(context);
            },
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Konfirmasi Logout'),
          content: const Text('Apakah kamu yakin ingin keluar dari aplikasi?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                Navigator.pop(dialogContext);
                final authProvider = context.read<AuthProvider>();
                await authProvider.logout();

                if (context.mounted) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const WelcomeScreen(),
                    ),
                    (route) => false,
                  );
                }
              },
              child: const Text(
                'Logout',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }
}
