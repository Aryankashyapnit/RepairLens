import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Brand mark combining a minimal smartphone silhouette and diagnostic lens.
class RepairLensLogoMark extends StatelessWidget {
  const RepairLensLogoMark({this.size = 34, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [palette.primary, palette.primaryPressed],
        ),
        borderRadius: BorderRadius.circular(size * 0.3),
        boxShadow: [
          BoxShadow(
            color: palette.primary.withValues(alpha: 0.22),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _LogoPainter(
          strokeColor: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF151311)
              : Colors.white,
        ),
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter({required this.strokeColor});

  final Color strokeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.08
      ..strokeCap = StrokeCap.round;

    final phoneRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.28,
        size.height * 0.18,
        size.width * 0.44,
        size.height * 0.64,
      ),
      Radius.circular(size.width * 0.09),
    );
    canvas.drawRRect(phoneRect, paint);

    // Diagnostic scan lens ring
    final center = Offset(size.width * 0.56, size.height * 0.54);
    canvas.drawCircle(center, size.width * 0.13, paint);
  }

  @override
  bool shouldRepaint(covariant _LogoPainter oldDelegate) =>
      oldDelegate.strokeColor != strokeColor;
}

/// Original 3D-inspired smartphone diagnostic hero illustration.
class SmartphoneDiagnosticIllustration extends StatelessWidget {
  const SmartphoneDiagnosticIllustration({this.height = 128, super.key});

  final double height;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _HeroPhonePainter(
          primary: palette.primary,
          primarySoft: palette.primarySoft,
          surface: palette.surface,
          border: palette.border,
          textPrimary: palette.textPrimary,
        ),
      ),
    );
  }
}

class _HeroPhonePainter extends CustomPainter {
  const _HeroPhonePainter({
    required this.primary,
    required this.primarySoft,
    required this.surface,
    required this.border,
    required this.textPrimary,
  });

  final Color primary;
  final Color primarySoft;
  final Color surface;
  final Color border;
  final Color textPrimary;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // Warm soft glow behind smartphone
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [primarySoft, primarySoft.withValues(alpha: 0.0)],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: size.height * 0.65));
    canvas.drawCircle(Offset(cx, cy), size.height * 0.65, glowPaint);

    // Subtle 3D chassis shadow
    final shadowRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx + 5, cy + 7),
        width: size.height * 0.52,
        height: size.height * 0.84,
      ),
      const Radius.circular(18),
    );
    canvas.drawRRect(
      shadowRect,
      Paint()..color = primary.withValues(alpha: 0.14),
    );

    // Smartphone body
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx, cy),
        width: size.height * 0.52,
        height: size.height * 0.84,
      ),
      const Radius.circular(18),
    );
    canvas.drawRRect(bodyRect, Paint()..color = surface);
    canvas.drawRRect(
      bodyRect,
      Paint()
        ..color = border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // Screen inset
    final screenRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx, cy + 2),
        width: size.height * 0.43,
        height: size.height * 0.69,
      ),
      const Radius.circular(12),
    );
    canvas.drawRRect(
      screenRect,
      Paint()..color = primarySoft.withValues(alpha: 0.55),
    );

    // Speaker notch pill
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, cy - size.height * 0.36),
          width: 18,
          height: 3.5,
        ),
        const Radius.circular(4),
      ),
      Paint()..color = border,
    );

    // Diagnostic scan lines inside screen
    final linePaint = Paint()
      ..color = primary.withValues(alpha: 0.35)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(cx - 16, cy - 12),
      Offset(cx + 12, cy - 12),
      linePaint,
    );
    canvas.drawLine(
      Offset(cx - 16, cy - 2),
      Offset(cx + 6, cy - 2),
      linePaint,
    );

    // Floating terracotta diagnostic lens badge
    final lensCenter = Offset(cx + size.height * 0.24, cy + size.height * 0.14);
    canvas.drawCircle(
      lensCenter,
      19,
      Paint()..color = primary,
    );
    canvas.drawCircle(
      lensCenter,
      19,
      Paint()
        ..color = surface
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    canvas.drawCircle(
      lensCenter,
      7.5,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
  }

  @override
  bool shouldRepaint(covariant _HeroPhonePainter oldDelegate) =>
      oldDelegate.primary != primary ||
      oldDelegate.surface != surface ||
      oldDelegate.border != border;
}
