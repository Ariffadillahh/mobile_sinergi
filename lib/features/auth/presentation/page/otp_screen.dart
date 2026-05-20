import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'package:sinergi_flutter/core/theme/app_colors.dart';
import 'package:sinergi_flutter/core/widgets/ornament_background.dart';
import 'package:sinergi_flutter/core/widgets/primary_button.dart';
import 'package:sinergi_flutter/features/auth/presentation/page/signIn_screen.dart';
import 'package:sinergi_flutter/features/auth/providers/auth_provider.dart'; // Sesuaikan path

class OtpScreen extends StatefulWidget {
  // Wajib menerima email dari halaman pendaftaran
  final String email;
  final bool isForgotPassword;

  const OtpScreen({
    Key? key,
    required this.email,
    this.isForgotPassword = false,
  }) : super(key: key);

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final List<TextEditingController> _otpControllers = List.generate(
    4,
    (index) => TextEditingController(),
  );

  Timer? _timer;

  int _otpLifetime = 300; 
  int _resendCooldown = 60; 

  bool get _isOtpExpired => _otpLifetime == 0;
  bool get _canResend => _resendCooldown == 0;

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void startTimer() {
    setState(() {
      _otpLifetime = 300; 
      _resendCooldown = 60; 
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (_otpLifetime == 0 && _resendCooldown == 0) {
        timer.cancel(); 
      } else {
        setState(() {
          if (_otpLifetime > 0) _otpLifetime--;
          if (_resendCooldown > 0) _resendCooldown--;
        });
      }
    });
  }

  String get timerString {
    int minutes = _otpLifetime ~/ 60;
    int seconds = _otpLifetime % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String get maskedEmail {
    final emailParts = widget.email.split('@');
    if (emailParts.length != 2) return widget.email;
    final name = emailParts[0];
    final domain = emailParts[1];
    if (name.length <= 3) return widget.email;
    return '${name.substring(0, 3)}****@$domain';
  }

  void _handleVerify() async {
    String otp = _otpControllers.map((c) => c.text).join();
    if (otp.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan 4 digit OTP!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    final authProvider = context.read<AuthProvider>();
    final isSuccess = widget.isForgotPassword
        ? await authProvider.verifyForgotPasswordOtp(widget.email, otp)
        : await authProvider.verifyOtp(widget.email, otp);

    if (!mounted) return;
    if (isSuccess) {
      final successMessage = widget.isForgotPassword
          ? 'Password berhasil direset! Silakan login.'
          : 'Verifikasi Berhasil! Silakan Login.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(successMessage), backgroundColor: Colors.green),
      );
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const SigninScreen()),
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.errorMessage ?? 'OTP Salah'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _handleResend() async {
    final authProvider = context.read<AuthProvider>();
    final isSuccess = widget.isForgotPassword
        ? await authProvider.resendForgotPasswordOtp(widget.email)
        : await authProvider.resendOtp(widget.email);
    if (!mounted) return;
    if (isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('OTP baru telah dikirim!'),
          backgroundColor: Colors.green,
        ),
      );
      for (var controller in _otpControllers) {
        controller.clear();
      }
      startTimer();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.errorMessage ?? 'Gagal mengirim ulang'),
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 50),
                      Center(
                        child: Text(
                          "Verification",
                          style: GoogleFonts.poppins(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 60),
                      Text(
                        "Enter your\nVerification Code",
                        style: GoogleFonts.poppins(
                          fontSize: 24,
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 30),

                      // Deretan Kotak OTP
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildOtpBox(0),
                          _buildOtpBox(1),
                          _buildOtpBox(2),
                          _buildOtpBox(3, isLast: true),
                        ],
                      ),
                      const SizedBox(height: 30),

                      // 3. Teks Timer utama memantau _isOtpExpired (5 menit)
                      Text(
                        _isOtpExpired ? "Kode OTP Expired!" : timerString,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: _isOtpExpired ? Colors.red : AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),

                      RichText(
                        text: TextSpan(
                          style: GoogleFonts.poppins(
                            color: Colors.black87,
                            fontSize: 14,
                            height: 1.5,
                          ),
                          children: [
                            const TextSpan(
                              text: "We send verification code to your\nemail ",
                            ),
                            TextSpan(
                              text: maskedEmail,
                              style: GoogleFonts.poppins(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const TextSpan(
                              text: ". You can\ncheck your inbox.",
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // 4. Tombol Resend memantau _canResend (1 menit)
                      GestureDetector(
                        onTap: (_canResend && !isLoading)
                            ? _handleResend
                            : null,
                        child: Text(
                          _canResend
                              ? "I didn't receive the code? Send again"
                              : "I didn't receive the code? Send again (${_resendCooldown}s)", // Menampilkan sisa detik cooldown
                          style: GoogleFonts.poppins(
                            color: _canResend ? AppColors.primary : Colors.grey,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            decoration: _canResend
                                ? TextDecoration.underline
                                : TextDecoration.none,
                          ),
                        ),
                      ),

                      const SizedBox(height: 40),

                      isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : PrimaryButton(
                              text: "Verify",
                              onPressed: _isOtpExpired
                                  ? () {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Waktu habis! Silakan minta kode baru.',
                                          ),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                    }
                                  : _handleVerify,
                            ),
                      const SizedBox(height: 30),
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

  Widget _buildOtpBox(int index, {bool isLast = false}) {
    return Container(
      height: 65,
      width: 65,
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _isOtpExpired ? Colors.grey : AppColors.primary,
          width: 1,
        ),
      ),
      child: Center(
        child: TextField(
          controller: _otpControllers[index],
          enabled: !_isOtpExpired,
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          maxLength: 1,
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
          decoration: const InputDecoration(
            counterText: "",
            border: InputBorder.none,
          ),
          onChanged: (value) {
            if (value.length == 1 && !isLast) {
              FocusScope.of(context).nextFocus();
            } else if (value.isEmpty && index > 0) {
              FocusScope.of(context).previousFocus();
            }
          },
        ),
      ),
    );
  }
}
