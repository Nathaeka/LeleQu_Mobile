import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class LeleQuLogo extends StatelessWidget {
  final double size;
  final bool lightMode;

  const LeleQuLogo({
    super.key,
    this.size = 44,
    this.lightMode = false,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = lightMode ? const Color(0x26FFFFFF) : AppColors.mintSurface;
    final iconColor = lightMode ? const Color(0xFFA7F3D0) : AppColors.primaryDarkGreen;
    final textColor = lightMode ? AppColors.white : AppColors.textPrimary;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.water_drop_rounded,
            color: iconColor,
            size: size * 0.56,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          'LeleQu',
          style: TextStyle(
            fontSize: size * 0.48,
            fontWeight: FontWeight.w700,
            color: textColor,
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }
}
