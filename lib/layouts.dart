import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:provider/provider.dart';
import 'package:sinergi_flutter/features/auth/providers/auth_provider.dart';
import 'package:sinergi_flutter/features/forum/presentation/page/forum_screen.dart';
import 'package:sinergi_flutter/features/home/presentation/page/home_screen.dart';
import 'package:sinergi_flutter/core/theme/app_colors.dart';
import 'package:sinergi_flutter/features/profile/presentation/page/profile_screen.dart';

class Layouts extends StatefulWidget {
  const Layouts({Key? key}) : super(key: key);

  @override
  State<Layouts> createState() => _LayoutsState();
}

class _LayoutsState extends State<Layouts> {
  int _selectedIndex = 0;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final String userRole = authProvider.userRole ?? 'MAHASISWA';

    final bool isAlumniOrMitra = userRole == 'ALUMNI' || userRole == 'MITRA';

    final List<Widget> pages = [
      isAlumniOrMitra ? const SearchScreen() : const HomeScreen(),
      const ForumScreen(),
      const NotificationScreen(),
      ProfileScreen(
        onMenuTap: () {
          _scaffoldKey.currentState?.openEndDrawer();
        },
      ),
    ];

    final List<GButton> navTabs = [
      isAlumniOrMitra
          ? const GButton(icon: Icons.search_rounded, text: 'Search')
          : const GButton(icon: Icons.home_rounded, text: 'Home'),
      const GButton(icon: Icons.forum_rounded, text: 'Forum'),
      const GButton(icon: Icons.notifications_rounded, text: 'Notifs'),
      const GButton(icon: Icons.person_rounded, text: 'Profile'),
    ];

    return Scaffold(
      key: _scaffoldKey, 
      extendBody: true,
      backgroundColor: Colors.white,
      endDrawer: const ProfileSidebar(),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: Container(
          key: ValueKey(_selectedIndex),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.white, Colors.grey.shade100],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: pages[_selectedIndex],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.only(left: 15, right: 15, bottom: 25),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.45),
                borderRadius: BorderRadius.circular(50),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 5,
                ),
                child: GNav(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  haptic: true,
                  curve: Curves.easeOutExpo,
                  duration: const Duration(milliseconds: 250),
                  gap: 10,
                  color: Colors.grey[700],
                  activeColor: AppColors.primary,
                  tabBackgroundColor: AppColors.primary.withOpacity(0.15),
                  rippleColor: AppColors.primary.withOpacity(0.2),
                  hoverColor: AppColors.primary.withOpacity(0.1),
                  iconSize: 27,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  textStyle: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                  selectedIndex: _selectedIndex,
                  onTabChange: (index) {
                    if (index == _selectedIndex) return;
                    setState(() {
                      _selectedIndex = index;
                    });
                  },
                  tabs: navTabs,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Dummy screen (biarkan seperti aslinya)
class SearchScreen extends StatelessWidget {
  const SearchScreen({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) =>
      const Center(child: Text('Search Page'));
}

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) =>
      const Center(child: Text('Notifs Page'));
}
