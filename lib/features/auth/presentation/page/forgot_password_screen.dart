import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'package:sinergi_flutter/core/theme/app_colors.dart';
import 'package:sinergi_flutter/core/widgets/ornament_background.dart';
import 'package:sinergi_flutter/core/widgets/primary_button.dart';
import 'package:sinergi_flutter/core/widgets/text_field.dart';
import 'package:sinergi_flutter/features/auth/presentation/page/otp_screen.dart';
import 'package:sinergi_flutter/features/auth/providers/auth_provider.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({Key? key}) : super(key: key);

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleContinue() async {
    final identifier = _identifierController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (identifier.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua field wajib diisi!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password dan Confirm Password tidak cocok!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final isSuccess = await authProvider.sendForgotPasswordOtp(
      identifier,
      password,
    );

    if (!mounted) return;

    if (isSuccess) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => OtpScreen(
            email: identifier,
            isForgotPassword: true, // <-- Penanda penting
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.errorMessage ?? 'Terjadi kesalahan'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      body: OrnamentBackground(
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 50),
                      Text(
                        "Forgot your password?",
                        style: GoogleFonts.poppins(
                          fontSize: 27,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                        textAlign: TextAlign.start,
                      ),
                      const SizedBox(height: 26),
                      Text(
                        "Don’t worry,\nwe’ll help you reset it.",
                        textAlign: TextAlign.start,
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          color: Colors.black,
                          fontWeight: FontWeight.w500,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 50),
                      Column(
                        children: [
                          AppTextField(
                            hintText: "Email",
                            controller: _identifierController,
                          ),
                          const SizedBox(height: 29),
                          AppTextField(
                            hintText: "New Password",
                            obscureText: true,
                            controller: _passwordController,
                          ),
                          const SizedBox(height: 29),
                          AppTextField(
                            hintText: "Confirm Password",
                            obscureText: true,
                            controller: _confirmPasswordController,
                          ),
                        ],
                      ),
                      const SizedBox(height: 30),
                      isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : PrimaryButton(
                              text: "Continue",
                              onPressed: _handleContinue,
                            ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
