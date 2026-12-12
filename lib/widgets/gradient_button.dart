import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class GradientButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool loading;

  const GradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13),
          gradient: loading
              ? null
              : const LinearGradient(
                  colors: [AppColors.primary, AppColors.buttonEnd],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight),
          color: loading ? AppColors.card : null,
          boxShadow: loading
              ? null
              : [
                  BoxShadow(
                      color: AppColors.primary.withOpacity(0.45),
                      blurRadius: 16,
                      offset: const Offset(0, 4))
                ],
        ),
        child: ElevatedButton(
          onPressed: loading ? null : onPressed,
          style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              disabledBackgroundColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13))),
          child: loading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                      color: AppColors.primaryLight, strokeWidth: 2.5))
              : Text(label,
                  style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.4)),
        ),
      ),
    );
  }
}
