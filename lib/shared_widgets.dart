
import 'package:flutter/material.dart';

import 'package:google_fonts/google_fonts.dart';

import '../../constants.dart';



// ─── Primary Button ────────────────────────────────────────────────────────────

class PrimaryButton extends StatelessWidget {

  final String label;

  final VoidCallback? onPressed;

  final bool isLoading;

  final IconData? icon;



  const PrimaryButton({

    super.key,

    required this.label,

    required this.onPressed,

    this.isLoading = false,

    this.icon,

  });



  @override

  Widget build(BuildContext context) {

    return SizedBox(

      width: double.infinity,

      height: 52,

      child: FilledButton(

        onPressed: isLoading ? null : onPressed,

        style: FilledButton.styleFrom(

          backgroundColor: AppColors.primary,

          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),

        ),

        child: isLoading

            ? const SizedBox(

                width: 20,

                height: 20,

                child: CircularProgressIndicator(

                    strokeWidth: 2, color: Colors.white),

              )

            : Row(

                mainAxisAlignment: MainAxisAlignment.center,

                children: [

                  if (icon != null) ...[

                    Icon(icon, size: 18),

                    const SizedBox(width: 8),

                  ],

                  Text(label,

                      style: GoogleFonts.inter(

                          fontSize: 16, fontWeight: FontWeight.w600)),

                ],

              ),

      ),

    );

  }

}



// ─── App Text Field ────────────────────────────────────────────────────────────

class AppTextField extends StatelessWidget {

  final String label;

  final String? hint;

  final TextEditingController controller;

  final bool obscureText;

  final TextInputType keyboardType;

  final String? Function(String?)? validator;

  final IconData? prefixIcon;

  final Widget? suffix;



  const AppTextField({

    super.key,

    required this.label,

    required this.controller,

    this.hint,

    this.obscureText = false,

    this.keyboardType = TextInputType.text,

    this.validator,

    this.prefixIcon,

    this.suffix,

  });



  @override

  Widget build(BuildContext context) {

    return TextFormField(

      controller: controller,

      obscureText: obscureText,

      keyboardType: keyboardType,

      validator: validator,

      style: GoogleFonts.inter(fontSize: 15, color: AppColors.textPrimary),

      decoration: InputDecoration(

        labelText: label,

        hintText: hint,

        prefixIcon: prefixIcon != null

            ? Icon(prefixIcon, color: AppColors.textMuted, size: 20)

            : null,

        suffix: suffix,

        labelStyle: GoogleFonts.inter(color: AppColors.textSecondary),

        filled: true,

        fillColor: Colors.white,

        border: OutlineInputBorder(

          borderRadius: BorderRadius.circular(12),

          borderSide: const BorderSide(color: AppColors.divider),

        ),

        enabledBorder: OutlineInputBorder(

          borderRadius: BorderRadius.circular(12),

          borderSide: const BorderSide(color: AppColors.divider),

        ),

        focusedBorder: OutlineInputBorder(

          borderRadius: BorderRadius.circular(12),

          borderSide: const BorderSide(color: AppColors.primary, width: 2),

        ),

        errorBorder: OutlineInputBorder(

          borderRadius: BorderRadius.circular(12),

          borderSide: const BorderSide(color: AppColors.danger),

        ),

      ),

    );

  }

}



// ─── Section Header ────────────────────────────────────────────────────────────

class SectionHeader extends StatelessWidget {

  final String title;

  final String? subtitle;



  const SectionHeader({super.key, required this.title, this.subtitle});



  @override

  Widget build(BuildContext context) {

    return Column(

      crossAxisAlignment: CrossAxisAlignment.start,

      children: [

        Text(title,

            style: GoogleFonts.inter(

                fontSize: 20,

                fontWeight: FontWeight.w700,

                color: AppColors.textPrimary)),

        if (subtitle != null) ...[

          const SizedBox(height: 4),

          Text(subtitle!,

              style: GoogleFonts.inter(

                  fontSize: 14, color: AppColors.textSecondary)),

        ],

      ],

    );

  }

}



// ─── Info Chip ─────────────────────────────────────────────────────────────────

class InfoChip extends StatelessWidget {

  final String label;

  final Color color;

  final Color textColor;



  const InfoChip({

    super.key,

    required this.label,

    this.color = AppColors.seatAvailable,

    this.textColor = AppColors.seatAvailableBorder,

  });



  @override

  Widget build(BuildContext context) {

    return Container(

      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),

      decoration: BoxDecoration(

        color: color,

        borderRadius: BorderRadius.circular(20),

      ),

      child: Text(label,

          style: GoogleFonts.inter(

              fontSize: 12, fontWeight: FontWeight.w600, color: textColor)),

    );

  }

}



// ─── Error Banner ──────────────────────────────────────────────────────────────

class ErrorBanner extends StatelessWidget {

  final String message;



  const ErrorBanner({super.key, required this.message});



  @override

  Widget build(BuildContext context) {

    return Container(

      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(

        color: const Color(0xFFFEF2F2),

        borderRadius: BorderRadius.circular(10),

        border: Border.all(color: const Color(0xFFFECACA)),

      ),

      child: Row(

        children: [

          const Icon(Icons.error_outline, color: AppColors.danger, size: 18),

          const SizedBox(width: 8),

          Expanded(

            child: Text(message,

                style: GoogleFonts.inter(fontSize: 13, color: AppColors.danger)),

          ),

        ],

      ),

    );

  }

}



// ─── Empty State ───────────────────────────────────────────────────────────────

class EmptyState extends StatelessWidget {

  final IconData icon;

  final String title;

  final String subtitle;



  const EmptyState({

    super.key,

    required this.icon,

    required this.title,

    required this.subtitle,

  });



  @override

  Widget build(BuildContext context) {

    return Center(

      child: Column(

        mainAxisAlignment: MainAxisAlignment.center,

        children: [

          Icon(icon, size: 64, color: AppColors.textMuted),

          const SizedBox(height: 16),

          Text(title,

              style: GoogleFonts.inter(

                  fontSize: 18,

                  fontWeight: FontWeight.w600,

                  color: AppColors.textSecondary)),

          const SizedBox(height: 8),

          Text(subtitle,

              textAlign: TextAlign.center,

              style: GoogleFonts.inter(fontSize: 14, color: AppColors.textMuted)),

        ],

      ),

    );

  }

}

