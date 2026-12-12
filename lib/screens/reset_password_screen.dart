import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_screen.dart';
import '../theme/app_colors.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _newPassController = TextEditingController();
  final _confirmPassController = TextEditingController();
  bool _loading = false;
  bool _showNew = false;
  bool _showConfirm = false;
  String _error = '';
  String _success = '';

  @override
  void dispose() {
    _newPassController.dispose();
    _confirmPassController.dispose();
    super.dispose();
  }

  Future<void> _resetPassword() async {
    final newPass = _newPassController.text.trim();
    final confirmPass = _confirmPassController.text.trim();

    if (newPass.isEmpty || confirmPass.isEmpty) {
      setState(() {
        _error = '⚠️ Please fill in all fields.';
      });
      return;
    }
    if (newPass.length < 6) {
      setState(() {
        _error = '⚠️ Password must be at least 6 characters.';
      });
      return;
    }
    if (newPass != confirmPass) {
      setState(() {
        _error = '❌ Passwords do not match.';
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = '';
      _success = '';
    });
    try {
      await Supabase.instance.client.auth.updateUser(
        UserAttributes(password: newPass),
      );
      setState(() {
        _success = '✅ Password updated successfully!';
      });
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => const LoginScreen()));
      }
    } catch (e) {
      setState(() {
        _error = '⚠️ Something went wrong. Please try again.';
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
                            child: Icon(Icons.lock_reset_rounded,
                                color: AppColors.accent, size: 36)),
                      ),
                      const SizedBox(height: 16),
                      ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                            colors: [
                              AppColors.primaryLight,
                              AppColors.accent
                            ]).createShader(bounds),
                        child: const Text('Reset Password',
                            style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: 0.5)),
                      ),
                      const SizedBox(height: 6),
                      const Text('Enter your new password below',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 14)),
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
                            // New password
                            TextField(
                              controller: _newPassController,
                              obscureText: !_showNew,
                              style: const TextStyle(
                                  color: AppColors.textPrimary, fontSize: 15),
                              cursorColor: AppColors.primaryLight,
                              decoration: InputDecoration(
                                hintText: 'New Password',
                                hintStyle: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 14),
                                prefixIcon: const Icon(
                                    Icons.lock_outline_rounded,
                                    color: AppColors.textSecondary,
                                    size: 20),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                      _showNew
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                      color: AppColors.textSecondary,
                                      size: 20),
                                  onPressed: () =>
                                      setState(() => _showNew = !_showNew),
                                ),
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
                                        color: AppColors.primary, width: 1.5)),
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Confirm password
                            TextField(
                              controller: _confirmPassController,
                              obscureText: !_showConfirm,
                              style: const TextStyle(
                                  color: AppColors.textPrimary, fontSize: 15),
                              cursorColor: AppColors.primaryLight,
                              decoration: InputDecoration(
                                hintText: 'Confirm Password',
                                hintStyle: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 14),
                                prefixIcon: const Icon(
                                    Icons.lock_outline_rounded,
                                    color: AppColors.textSecondary,
                                    size: 20),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                      _showConfirm
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                      color: AppColors.textSecondary,
                                      size: 20),
                                  onPressed: () => setState(
                                      () => _showConfirm = !_showConfirm),
                                ),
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
                                        color: AppColors.primary, width: 1.5)),
                              ),
                            ),
                            const SizedBox(height: 16),

                            if (_error.isNotEmpty)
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

                            if (_success.isNotEmpty)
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
                                  onPressed: _loading ? null : _resetPassword,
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
                                      : const Text('Update Password 🔐',
                                          style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                              letterSpacing: 0.4)),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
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
