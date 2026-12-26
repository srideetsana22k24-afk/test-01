import 'package:flutter/material.dart';
import '../theme/exam_calm_theme.dart';

class ExamCalmLogo extends StatelessWidget {
  const ExamCalmLogo({
    super.key,
    this.showTagline = true,
    this.size = 36,
  });

  final bool showTagline;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: Size.square(size),
          painter: _LogoMarkPainter(),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'ExamCalm',
              style: TextStyle(
                fontSize: 17.5,
                fontWeight: FontWeight.w700,
                height: 1.1,
                letterSpacing: -0.4,
                color: p.inkPrimary,
              ),
            ),
            if (showTagline)
              Text(
                'Calm revision studio',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  height: 1.15,
                  color: p.inkMuted,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _LogoMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(size.width * 0.34));
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF7C68BE),
          Color(0xFF5C8BB5),
          Color(0xFF4F9076),
        ],
      ).createShader(rect);
    canvas.drawRRect(rrect, bgPaint);

    final sx = size.width / 36;
    final wavePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2 * sx
      ..strokeCap = StrokeCap.round
      ..color = Colors.white;

    final path1 = Path()
      ..moveTo(9 * sx, 21.5 * sx)
      ..cubicTo(12.2 * sx, 16.5 * sx, 16.2 * sx, 14.5 * sx, 18 * sx, 14.5 * sx)
      ..cubicTo(19.8 * sx, 14.5 * sx, 23.8 * sx, 16.5 * sx, 27 * sx, 21.5 * sx);
    canvas.drawPath(path1, wavePaint);

    final wavePaint2 = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0 * sx
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.78);

    final path2 = Path()
      ..moveTo(12.5 * sx, 24.5 * sx)
      ..cubicTo(14.8 * sx, 22.1 * sx, 16.5 * sx, 21 * sx, 18 * sx, 21 * sx)
      ..cubicTo(19.5 * sx, 21 * sx, 21.2 * sx, 22.1 * sx, 23.5 * sx, 24.5 * sx);
    canvas.drawPath(path2, wavePaint2);

    canvas.drawCircle(
      Offset(18 * sx, 10.2 * sx),
      2.2 * sx,
      Paint()..color = Colors.white.withValues(alpha: 0.92),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
