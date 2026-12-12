import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_screen.dart';
import 'reset_password_screen.dart';
import '../utils/error_helper.dart';
import '../theme/app_colors.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  bool _loading = false;
  bool _otpSent = false;
  String _error = '';
  String _success = '';

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      setState(() {
        _error = '📧 Please enter your email.';
      });
      return;
    }
    if (!isValidEmail(email)) {
      setState(() {
        _error = '📧 Please enter a valid email address.';
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = '';
      _success = '';
    });
    try {
      await Supabase.instance.client.auth.signInWithOtp(
        email: email,
        shouldCreateUser: false,
      );
      setState(() {
        _otpSent = true;
        _success = '✅ OTP sent! Check your email.';
      });
    } catch (e) {
      setState(() {
        _error = friendlyError(e.toString());
      });
    } finally {
      if (mounted)
        setState(() {
          _loading = false;
        });
    }
  }

  Future<void> _verifyOtp() async {
    final otp = _otpController.text.trim();
    if (otp.isEmpty || otp.length < 6) {
      setState(() {
        _error = '⚠️ Please enter the 6-digit OTP.';
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      await Supabase.instance.client.auth.verifyOTP(
        email: _emailController.text.trim(),
        token: otp,
        type: OtpType.email,
      );
      if (mounted) {
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => const ResetPasswordScreen()));
      }
    } catch (e) {
      setState(() {
        _error = '❌ Invalid or expired OTP. Please try again.';
      });
    } finally {
      if (mounted)
        setState(() {
          _loading = false;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          Positioned(
              top: -120,
              left: -80,
              child: Container(
                  width: 380,
                  height: 380,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary.withOpacity(0.25)))),
          Positioned(
              bottom: -100,
              right: -60,
              child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.accent.withOpacity(0.15)))),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header
                    Column(children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.card,
                          border: Border.all(
                              color: AppColors.primary.withOpacity(0.6),
                              width: 2),
                          boxShadow: [
                            BoxShadow(
                                color: AppColors.primary.withOpacity(0.35),
                                blurRadius: 24,
                                spreadRadius: 2)
                          ],
                        ),
                        child: const Center(
                            child: Text('🔐', style: TextStyle(fontSize: 36))),
                      ),
                      const SizedBox(height: 16),
                      ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                            colors: [
                              AppColors.primaryLight,
                              AppColors.accent
                            ]).createShader(bounds),
                        child: const Text('Forgot Password',
                            style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: 0.5)),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _otpSent
                            ? 'Enter the OTP sent to your email'
                            : 'Enter your email to receive an OTP',
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 14),
                        textAlign: TextAlign.center,
                      ),
                    ]),
                    const SizedBox(height: 36),

                    // Card
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.border),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(0.4),
                              blurRadius: 32,
                              offset: const Offset(0, 8))
                        ],
                      ),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (!_otpSent) ...[
                              // Email field
                              TextField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                style: const TextStyle(
                                    color: AppColors.textPrimary, fontSize: 15),
                                cursorColor: AppColors.primaryLight,
                                decoration: InputDecoration(
                                  hintText: 'Email',
                                  hintStyle: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 14),
                                  prefixIcon: const Icon(Icons.email_outlined,
                                      color: AppColors.textSecondary, size: 20),
                                  filled: true,
                                  fillColor: AppColors.card,
                                  contentPadding: const EdgeInsets.symmetric(
                                      vertical: 14, horizontal: 16),
                                  border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                          color: AppColors.border)),
                                  enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                          color: AppColors.border)),
                                  focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                          color: AppColors.primary,
                                          width: 1.5)),
                                ),
                              ),
                            ] else ...[
                              // OTP field
                              Text(
                                  'OTP sent to: ${_emailController.text.trim()}',
                                  style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 13),
                                  textAlign: TextAlign.center),
                              const SizedBox(height: 16),
                              TextField(
                                controller: _otpController,
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                maxLength: 6,
                                style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 28,
                                    letterSpacing: 10,
                                    fontWeight: FontWeight.bold),
                                decoration: InputDecoration(
                                  hintText: '------',
                                  hintStyle: const TextStyle(
                                      color: AppColors.textSecondary,
                                      letterSpacing: 8),
                                  counterText: '',
                                  filled: true,
                                  fillColor: AppColors.card,
                                  border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                          color: AppColors.border)),
                                  enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                          color: AppColors.border)),
                                  focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                          color: AppColors.primary,
                                          width: 1.5)),
                                ),
                              ),
                            ],

                            if (_error.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 12),
                                decoration: BoxDecoration(
                                    color: AppColors.danger.withOpacity(0.10),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                        color: AppColors.danger
                                            .withOpacity(0.35))),
                                child: Row(children: [
                                  const Icon(Icons.warning_amber_rounded,
                                      color: AppColors.errorSoft, size: 18),
                                  const SizedBox(width: 10),
                                  Expanded(
                                      child: Text(_error,
                                          style: const TextStyle(
                                              color: AppColors.errorSoft,
                                              fontSize: 13,
                                              height: 1.45))),
                                ]),
                              ),
                            ],

                            if (_success.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 12),
                                decoration: BoxDecoration(
                                    color: AppColors.success.withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                        color: AppColors.success
                                            .withOpacity(0.30))),
                                child: Row(children: [
                                  const Icon(Icons.check_circle_outline_rounded,
                                      color: AppColors.successSoft, size: 18),
                                  const SizedBox(width: 10),
                                  Expanded(
                                      child: Text(_success,
                                          style: const TextStyle(
                                              color: AppColors.successSoft,
                                              fontSize: 13,
                                              height: 1.45))),
                                ]),
                              ),
                            ],

                            const SizedBox(height: 20),

                            // Button
                            SizedBox(
                              height: 50,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(13),
                                  gradient: _loading
                                      ? null
                                      : const LinearGradient(
                                          colors: [
                                              AppColors.primary,
                                              AppColors.buttonEnd
                                            ],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight),
                                  color: _loading ? AppColors.card : null,
                                  boxShadow: _loading
                                      ? null
                                      : [
                                          BoxShadow(
                                              color: AppColors.primary
                                                  .withOpacity(0.45),
                                              blurRadius: 16,
                                              offset: const Offset(0, 4))
                                        ],
                                ),
                                child: ElevatedButton(
                                  onPressed: _loading
                                      ? null
                                      : (_otpSent ? _verifyOtp : _sendOtp),
                                  style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.transparent,
                                      shadowColor: Colors.transparent,
                                      disabledBackgroundColor:
                                          Colors.transparent,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(13))),
                                  child: _loading
                                      ? const SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                              color: AppColors.primaryLight,
                                              strokeWidth: 2.5))
                                      : Text(
                                          _otpSent
                                              ? 'Verify OTP ✓'
                                              : 'Send OTP 📧',
                                          style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                              letterSpacing: 0.4)),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),

                            if (_otpSent)
                              TextButton(
                                onPressed: _loading
                                    ? null
                                    : () => setState(() {
                                          _otpSent = false;
                                          _error = '';
                                          _success = '';
                                          _otpController.clear();
                                        }),
                                child: const Text('← Change Email',
                                    style: TextStyle(color: AppColors.accent)),
                              ),

                            TextButton(
                              onPressed: () => Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const LoginScreen())),
                              child: const Text('← Back to Login',
                                  style: TextStyle(color: AppColors.accent)),
                            ),
                          ]),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
