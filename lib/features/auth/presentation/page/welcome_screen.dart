import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sinergi_flutter/core/theme/app_colors.dart';
import 'package:sinergi_flutter/core/widgets/ornament_background.dart';
import 'package:sinergi_flutter/core/widgets/primary_button.dart';
import 'package:sinergi_flutter/core/widgets/secondary_button.dart';
import 'package:sinergi_flutter/features/auth/presentation/page/signIn_screen.dart';
import 'package:sinergi_flutter/features/auth/presentation/page/signUp_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: OrnamentBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  "assets/svgs/welcome.svg",
                  width: MediaQuery.of(context).size.width * 0.80,
                ),
                const SizedBox(height: 30),
                Text(
                  "Collaborate. Share.\nand Grow.",
                  style: GoogleFonts.poppins(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 20),
                Text(
                  "Exchange ideas, learn, and grow as one \ncommunity.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.black54,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 40),

                PrimaryButton(
                  text: "Get Started",
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SigninScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),

                SecondaryButton(
                  text: "Create Account",
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SignupScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
