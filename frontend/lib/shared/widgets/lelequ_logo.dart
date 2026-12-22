import 'package:flutter/material.dart';
import 'package:lelequ/core/theme/app_colors.dart';

class LeleQuLogo extends StatelessWidget {
  final double size;
  final bool lightMode;
  final String? subtitle;

  const LeleQuLogo({
    super.key,
    this.size = 40,
    this.lightMode = false,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = lightMode ? AppColors.white : AppColors.primaryDarkGreen;
    final subColor =
        lightMode ? AppColors.mintSurface : AppColors.textSecondary;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          padding: EdgeInsets.all(lightMode ? size * 0.12 : 0),
          decoration: BoxDecoration(
            color: lightMode ? AppColors.white : AppColors.mintSurface,
            borderRadius: BorderRadius.circular(size * 0.28),
            boxShadow: lightMode
                ? const [
                    BoxShadow(
                      color: Color(0x22000000),
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(size * 0.22),
            child: CustomPaint(
              painter: _LeleQuEmblemPainter(),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'LeleKu',
              style: TextStyle(
                fontSize: subtitle != null ? size * 0.42 : size * 0.48,
                fontWeight: FontWeight.w800,
                color: textColor,
                letterSpacing: -0.3,
                height: 1.1,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 1),
              Text(
                subtitle!,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: subColor,
                  height: 1.15,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _LeleQuEmblemPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bgPaint = Paint()..color = AppColors.mintSurface;
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bgPaint);

    // Tail fin
    final tailPaint = Paint()..color = AppColors.accentGreen;
    final tailPath = Path()
      ..moveTo(w * 0.26, h * 0.54)
      ..lineTo(w * 0.16, h * 0.43)
      ..lineTo(w * 0.16, h * 0.64)
      ..close();
    canvas.drawPath(tailPath, tailPaint);

    // Catfish body
    final bodyPaint = Paint()..color = AppColors.primaryDarkGreen;
    final bodyPath = Path()
      ..moveTo(w * 0.25, h * 0.54)
      ..cubicTo(w * 0.33, h * 0.39, w * 0.53, h * 0.34, w * 0.74, h * 0.41)
      ..cubicTo(w * 0.79, h * 0.43, w * 0.83, h * 0.47, w * 0.84, h * 0.51)
      ..cubicTo(w * 0.80, h * 0.57, w * 0.74, h * 0.61, w * 0.65, h * 0.63)
      ..cubicTo(w * 0.50, h * 0.66, w * 0.35, h * 0.63, w * 0.25, h * 0.54)
      ..close();
    canvas.drawPath(bodyPath, bodyPaint);

    // Eye
    canvas.drawCircle(
      Offset(w * 0.68, h * 0.49),
      w * 0.036,
      Paint()..color = AppColors.white,
    );

    // Whiskers
    final whisker1 = Paint()
      ..color = AppColors.accentGreen
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.042
      ..strokeCap = StrokeCap.round;
    final w1Path = Path()
      ..moveTo(w * 0.79, h * 0.55)
      ..quadraticBezierTo(w * 0.85, h * 0.58, w * 0.88, h * 0.63);
    canvas.drawPath(w1Path, whisker1);

    final whisker2 = Paint()
      ..color = AppColors.primaryDarkGreen
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.036
      ..strokeCap = StrokeCap.round;
    final w2Path = Path()
      ..moveTo(w * 0.77, h * 0.58)
      ..quadraticBezierTo(w * 0.81, h * 0.62, w * 0.83, h * 0.67);
    canvas.drawPath(w2Path, whisker2);

    // Water wave
    final wavePaint = Paint()
      ..color = AppColors.accentGreen
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.048
      ..strokeCap = StrokeCap.round;
    final wavePath = Path()
      ..moveTo(w * 0.28, h * 0.76)
      ..quadraticBezierTo(w * 0.36, h * 0.71, w * 0.44, h * 0.76)
      ..quadraticBezierTo(w * 0.52, h * 0.81, w * 0.60, h * 0.76)
      ..quadraticBezierTo(w * 0.68, h * 0.71, w * 0.76, h * 0.76);
    canvas.drawPath(wavePath, wavePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
