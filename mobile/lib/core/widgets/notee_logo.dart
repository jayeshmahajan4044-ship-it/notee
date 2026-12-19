import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

class NoteeLogoMark extends StatelessWidget {
  const NoteeLogoMark({
    super.key,
    this.size = 40,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.noteeColors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colors.isDark ? colors.primaryAccent : colors.primaryText,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: CustomPaint(
        painter: _NoteeMarkPainter(
          strokeColor: colors.isDark ? colors.onPrimaryAccent : colors.primaryAccent,
          accentDotColor: colors.isDark ? colors.secondaryAccent : Colors.white,
        ),
      ),
    );
  }
}

class _NoteeMarkPainter extends CustomPainter {
  const _NoteeMarkPainter({
    required this.strokeColor,
    required this.accentDotColor,
  });

  final Color strokeColor;
  final Color accentDotColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Minimal folded note outline + crisp checkmark stroke
    final checkPaint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.11
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(w * 0.27, h * 0.52)
      ..lineTo(w * 0.44, h * 0.68)
      ..lineTo(w * 0.74, h * 0.34);

    canvas.drawPath(path, checkPaint);

    // Subtle geometric anchor dot at top-left
    final dotPaint = Paint()..color = accentDotColor;
    canvas.drawCircle(Offset(w * 0.30, h * 0.30), w * 0.055, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _NoteeMarkPainter oldDelegate) =>
      oldDelegate.strokeColor != strokeColor ||
      oldDelegate.accentDotColor != accentDotColor;
}

class NoteeBrandHeader extends StatelessWidget {
  const NoteeBrandHeader({
    super.key,
    this.markSize = 36,
    this.fontSize = 22,
  });

  final double markSize;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final colors = context.noteeColors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        NoteeLogoMark(size: markSize),
        const SizedBox(width: AppSpacing.s12),
        Text(
          'Notee',
          style: context.textTheme.headlineMedium?.copyWith(
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.6,
            color: colors.primaryText,
          ),
        ),
      ],
    );
  }
}
