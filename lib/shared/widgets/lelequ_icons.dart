import 'package:flutter/material.dart';

enum LeleQuIconType {
  home,
  pond,
  monitoring,
  harvest,
  profile,
  bell,
  back,
  search,
  droplet,
  heart,
  feed,
  alert,
  check,
  clock,
  lock,
  calendar,
  chevronRight,
  logout,
  plus,
  info,
  camera,
  key,
  phone,
  mail,
}

/// Exact 24x24 stroke-vector icon renderer matching the SVG icons in
/// `lelequ_employee_prototype.html`.
class LeleQuIcon extends StatelessWidget {
  final LeleQuIconType type;
  final double size;
  final Color? color;
  final double strokeWidth;

  const LeleQuIcon(
    this.type, {
    super.key,
    this.size = 18,
    this.color,
    this.strokeWidth = 2.0,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedColor =
        color ?? IconTheme.of(context).color ?? const Color(0xFF1F2937);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _LeleQuIconPainter(
          type: type,
          color: resolvedColor,
          strokeWidth: strokeWidth,
        ),
      ),
    );
  }
}

class _LeleQuIconPainter extends CustomPainter {
  final LeleQuIconType type;
  final Color color;
  final double strokeWidth;

  const _LeleQuIconPainter({
    required this.type,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 24.0;
    final sy = size.height / 24.0;
    canvas.save();
    canvas.scale(sx, sy);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (type) {
      case LeleQuIconType.home:
        final roof = Path()
          ..moveTo(3, 10.5)
          ..lineTo(12, 3)
          ..lineTo(21, 10.5);
        final body = Path()
          ..moveTo(5, 9.5)
          ..lineTo(5, 20)
          ..quadraticBezierTo(5, 21, 6, 21)
          ..lineTo(18, 21)
          ..quadraticBezierTo(19, 21, 19, 20)
          ..lineTo(19, 9.5);
        final door = Path()
          ..moveTo(9, 21)
          ..lineTo(9, 15)
          ..lineTo(15, 15)
          ..lineTo(15, 21);
        canvas.drawPath(roof, paint);
        canvas.drawPath(body, paint);
        canvas.drawPath(door, paint);
        break;

      case LeleQuIconType.pond:
        void drawWave(double y) {
          final p = Path()
            ..moveTo(2, y)
            ..quadraticBezierTo(5, y - 2.5, 8, y)
            ..quadraticBezierTo(11, y + 2.5, 14, y)
            ..quadraticBezierTo(17, y - 2.5, 20, y)
            ..lineTo(22, y);
          canvas.drawPath(p, paint);
        }
        drawWave(7);
        drawWave(12);
        drawWave(17);
        break;

      case LeleQuIconType.monitoring:
        final board = Path()
          ..moveTo(9, 5)
          ..lineTo(7, 5)
          ..quadraticBezierTo(5, 5, 5, 7)
          ..lineTo(5, 19)
          ..quadraticBezierTo(5, 21, 7, 21)
          ..lineTo(17, 21)
          ..quadraticBezierTo(19, 21, 19, 19)
          ..lineTo(19, 7)
          ..quadraticBezierTo(19, 5, 17, 5)
          ..lineTo(15, 5);
        canvas.drawPath(board, paint);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(9, 3, 6, 4),
            const Radius.circular(1),
          ),
          paint,
        );
        final pulse = Path()
          ..moveTo(8, 13)
          ..lineTo(10, 13)
          ..lineTo(11.5, 10.5)
          ..lineTo(13, 15)
          ..lineTo(14.5, 13)
          ..lineTo(16, 13);
        canvas.drawPath(pulse, paint);
        break;

      case LeleQuIconType.harvest:
        final hex = Path()
          ..moveTo(12, 2.3)
          ..lineTo(20.5, 7.2)
          ..lineTo(20.5, 16.8)
          ..lineTo(12, 21.7)
          ..lineTo(3.5, 16.8)
          ..lineTo(3.5, 7.2)
          ..close();
        final top = Path()
          ..moveTo(3.5, 7.2)
          ..lineTo(12, 12)
          ..lineTo(20.5, 7.2);
        canvas.drawPath(hex, paint);
        canvas.drawPath(top, paint);
        canvas.drawLine(const Offset(12, 21.7), const Offset(12, 12), paint);
        break;

      case LeleQuIconType.profile:
        canvas.drawCircle(const Offset(12, 8), 4, paint);
        final shoulders = Path()
          ..moveTo(4, 20)
          ..quadraticBezierTo(6.2, 14.5, 12, 14.5)
          ..quadraticBezierTo(17.8, 14.5, 20, 20);
        canvas.drawPath(shoulders, paint);
        break;

      case LeleQuIconType.bell:
        final bell = Path()
          ..moveTo(18, 8)
          ..arcToPoint(
            const Offset(6, 8),
            radius: const Radius.circular(6),
            clockwise: false,
          )
          ..cubicTo(6, 15, 3, 17, 3, 17)
          ..lineTo(21, 17)
          ..cubicTo(21, 17, 18, 15, 18, 8);
        final clapper = Path()
          ..moveTo(13.73, 21)
          ..arcToPoint(
            const Offset(10.27, 21),
            radius: const Radius.circular(2),
          );
        canvas.drawPath(bell, paint);
        canvas.drawPath(clapper, paint);
        break;

      case LeleQuIconType.back:
        final p = Path()
          ..moveTo(15, 18)
          ..lineTo(9, 12)
          ..lineTo(15, 6);
        canvas.drawPath(p, paint..strokeWidth = strokeWidth + 0.2);
        break;

      case LeleQuIconType.search:
        canvas.drawCircle(const Offset(11, 11), 7, paint);
        canvas.drawLine(const Offset(21, 21), const Offset(16.65, 16.65), paint);
        break;

      case LeleQuIconType.droplet:
        final drop = Path()
          ..moveTo(12, 2.7)
          ..lineTo(17.66, 8.35)
          ..arcToPoint(
            const Offset(6.34, 8.35),
            radius: const Radius.circular(8),
            largeArc: true,
          )
          ..close();
        canvas.drawPath(drop, paint);
        break;

      case LeleQuIconType.heart:
        final p = Path()
          ..moveTo(22, 12)
          ..lineTo(18, 12)
          ..lineTo(15, 21)
          ..lineTo(9, 3)
          ..lineTo(6, 12)
          ..lineTo(2, 12);
        canvas.drawPath(p, paint);
        break;

      case LeleQuIconType.feed:
        canvas.drawLine(const Offset(4, 12), const Offset(20, 12), paint);
        final bowl = Path()
          ..moveTo(5, 12)
          ..arcToPoint(
            const Offset(19, 12),
            radius: const Radius.circular(7),
            clockwise: false,
          );
        canvas.drawPath(bowl, paint);
        canvas.drawLine(const Offset(9, 7), const Offset(10, 9), paint);
        canvas.drawLine(const Offset(15, 7), const Offset(14, 9), paint);
        break;

      case LeleQuIconType.alert:
        final tri = Path()
          ..moveTo(10.29, 3.86)
          ..lineTo(1.82, 18)
          ..quadraticBezierTo(1.1, 19.8, 3.53, 21)
          ..lineTo(20.47, 21)
          ..quadraticBezierTo(22.9, 19.8, 22.18, 18)
          ..lineTo(13.71, 3.86)
          ..quadraticBezierTo(12, 1.8, 10.29, 3.86)
          ..close();
        canvas.drawPath(tri, paint);
        canvas.drawLine(const Offset(12, 9), const Offset(12, 13), paint);
        canvas.drawLine(const Offset(12, 17), const Offset(12.01, 17), paint);
        break;

      case LeleQuIconType.check:
        final p = Path()
          ..moveTo(20, 6)
          ..lineTo(9, 17)
          ..lineTo(4, 12);
        canvas.drawPath(p, paint..strokeWidth = strokeWidth + 0.4);
        break;

      case LeleQuIconType.clock:
        canvas.drawCircle(const Offset(12, 12), 9, paint);
        final hands = Path()
          ..moveTo(12, 7)
          ..lineTo(12, 12)
          ..lineTo(15, 15);
        canvas.drawPath(hands, paint);
        break;

      case LeleQuIconType.lock:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(3, 11, 18, 11),
            const Radius.circular(2.5),
          ),
          paint,
        );
        final shackle = Path()
          ..moveTo(7, 11)
          ..lineTo(7, 7)
          ..arcToPoint(
            const Offset(17, 7),
            radius: const Radius.circular(5),
          )
          ..lineTo(17, 11);
        canvas.drawPath(shackle, paint);
        break;

      case LeleQuIconType.calendar:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(3, 4, 18, 18),
            const Radius.circular(2.5),
          ),
          paint,
        );
        canvas.drawLine(const Offset(16, 2), const Offset(16, 6), paint);
        canvas.drawLine(const Offset(8, 2), const Offset(8, 6), paint);
        canvas.drawLine(const Offset(3, 10), const Offset(21, 10), paint);
        break;

      case LeleQuIconType.chevronRight:
        final p = Path()
          ..moveTo(9, 18)
          ..lineTo(15, 12)
          ..lineTo(9, 6);
        canvas.drawPath(p, paint);
        break;

      case LeleQuIconType.logout:
        final door = Path()
          ..moveTo(9, 21)
          ..lineTo(5, 21)
          ..quadraticBezierTo(3, 21, 3, 19)
          ..lineTo(3, 5)
          ..quadraticBezierTo(3, 3, 5, 3)
          ..lineTo(9, 3);
        final arrow = Path()
          ..moveTo(16, 17)
          ..lineTo(21, 12)
          ..lineTo(16, 7);
        canvas.drawPath(door, paint);
        canvas.drawPath(arrow, paint);
        canvas.drawLine(const Offset(21, 12), const Offset(9, 12), paint);
        break;

      case LeleQuIconType.plus:
        canvas.drawLine(
          const Offset(12, 5),
          const Offset(12, 19),
          paint..strokeWidth = strokeWidth + 0.3,
        );
        canvas.drawLine(
          const Offset(5, 12),
          const Offset(19, 12),
          paint,
        );
        break;

      case LeleQuIconType.info:
        canvas.drawCircle(const Offset(12, 12), 9, paint);
        canvas.drawLine(const Offset(12, 16), const Offset(12, 12), paint);
        canvas.drawLine(const Offset(12, 8), const Offset(12.01, 8), paint);
        break;

      case LeleQuIconType.camera:
        final cam = Path()
          ..moveTo(23, 19)
          ..quadraticBezierTo(23, 21, 21, 21)
          ..lineTo(3, 21)
          ..quadraticBezierTo(1, 21, 1, 19)
          ..lineTo(1, 8)
          ..quadraticBezierTo(1, 6, 3, 6)
          ..lineTo(7, 6)
          ..lineTo(9, 3)
          ..lineTo(15, 3)
          ..lineTo(17, 6)
          ..lineTo(21, 6)
          ..quadraticBezierTo(23, 6, 23, 8)
          ..close();
        canvas.drawPath(cam, paint);
        canvas.drawCircle(const Offset(12, 13), 4, paint);
        break;

      case LeleQuIconType.key:
        canvas.drawCircle(const Offset(7.5, 15.5), 4.5, paint);
        canvas.drawLine(const Offset(10.8, 12.2), const Offset(20.5, 2.5), paint);
        canvas.drawLine(const Offset(17.5, 5.5), const Offset(20, 8), paint);
        canvas.drawLine(const Offset(14.5, 8.5), const Offset(16.8, 10.8), paint);
        break;

      case LeleQuIconType.phone:
        final p = Path()
          ..moveTo(5.5, 3)
          ..lineTo(8.5, 3)
          ..lineTo(10, 8)
          ..lineTo(7.5, 9.8)
          ..quadraticBezierTo(9.5, 14.5, 14.2, 16.5)
          ..lineTo(16, 14)
          ..lineTo(21, 15.5)
          ..lineTo(21, 18.5)
          ..quadraticBezierTo(21, 21, 18.5, 21)
          ..cubicTo(9.5, 21, 3, 14.5, 3, 5.5)
          ..quadraticBezierTo(3, 3, 5.5, 3)
          ..close();
        canvas.drawPath(p, paint);
        break;

      case LeleQuIconType.mail:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(2, 4, 20, 16),
            const Radius.circular(2.5),
          ),
          paint,
        );
        final flap = Path()
          ..moveTo(22, 6)
          ..lineTo(12, 13)
          ..lineTo(2, 6);
        canvas.drawPath(flap, paint);
        break;
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LeleQuIconPainter oldDelegate) {
    return oldDelegate.type != type ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
