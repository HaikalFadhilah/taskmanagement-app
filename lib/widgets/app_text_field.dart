import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class AppTextField extends StatelessWidget {
  final String label;
  final String? hint;
  final String? helperRight;
  final TextEditingController? controller;
  final bool obscureText;
  final Widget? suffix;
  final IconData? prefixIcon;
  final TextInputType? keyboardType;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final bool labelUppercase;

  const AppTextField({
    super.key,
    required this.label,
    this.hint,
    this.helperRight,
    this.controller,
    this.obscureText = false,
    this.suffix,
    this.prefixIcon,
    this.keyboardType,
    this.errorText,
    this.onChanged,
    this.labelUppercase = false,
  });

  @override
  Widget build(BuildContext context) {
    final labelStyle = TextStyle(
      fontSize: labelUppercase ? 12 : 14,
      fontWeight: FontWeight.w600,
      color: AppColors.textMuted,
      letterSpacing: labelUppercase ? 0.8 : 0,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                labelUppercase ? label.toUpperCase() : label,
                style: labelStyle,
              ),
            ),
            if (helperRight != null)
              Text(
                helperRight!,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSubtle,
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          onChanged: onChanged,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.text,
          ),
          decoration: InputDecoration(
            hintText: hint,
            errorText: errorText,
            prefixIcon: prefixIcon == null
                ? null
                : Icon(prefixIcon, size: 20, color: AppColors.textMuted),
            suffixIcon: suffix,
          ),
        ),
      ],
    );
  }
}
