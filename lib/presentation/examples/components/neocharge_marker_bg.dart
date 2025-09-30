import 'package:flutter/material.dart';

class NeoChargeMarkerBgShape extends StatelessWidget {
  final double width;
  final double height;
  final Color color;

  const NeoChargeMarkerBgShape({
    super.key,
    this.width = 48,
    this.height = 59,
    this.color = const Color(0xFF07C355), // Default to NeoCharge green
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, height),
      painter: _NeoChargeUnionPainter(color),
    );
  }
}

class _NeoChargeUnionPainter extends CustomPainter {
  final Color color;

  _NeoChargeUnionPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // Add a subtle shadow effect for NeoCharge theme
    final shadowPaint = Paint()
      ..color = color.withOpacity(0.3)
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(size.width * 0.5, 0)
      ..cubicTo(
        size.width * 0.2192, 0,
        0, size.height * 0.1785,
        0, size.height * 0.3985,
      )
      ..cubicTo(
        0, size.height * 0.7023,
        size.width * 0.5, size.height * 0.9984,
        size.width * 0.5, size.height * 0.9984,
      )
      ..cubicTo(
        size.width * 0.5, size.height * 0.9984,
        size.width, size.height * 0.7023,
        size.width, size.height * 0.3985,
      )
      ..cubicTo(
        size.width, size.height * 0.1785,
        size.width * 0.7808, 0,
        size.width * 0.5, 0,
      )
      ..close();

    // Draw shadow first (slightly offset)
    canvas.save();
    canvas.translate(2, 2);
    canvas.drawPath(path, shadowPaint);
    canvas.restore();

    // Draw main shape
    canvas.drawPath(path, paint);

    // Add a subtle highlight for NeoCharge theme
    final highlightPaint = Paint()
      ..color = Colors.white.withOpacity(0.2)
      ..style = PaintingStyle.fill;

    final highlightPath = Path()
      ..moveTo(size.width * 0.5, 0)
      ..cubicTo(
        size.width * 0.2192, 0,
        0, size.height * 0.1785,
        0, size.height * 0.3985,
      )
      ..cubicTo(
        0, size.height * 0.7023,
        size.width * 0.5, size.height * 0.9984,
        size.width * 0.5, size.height * 0.9984,
      )
      ..cubicTo(
        size.width * 0.5, size.height * 0.9984,
        size.width, size.height * 0.7023,
        size.width, size.height * 0.3985,
      )
      ..cubicTo(
        size.width, size.height * 0.1785,
        size.width * 0.7808, 0,
        size.width * 0.5, 0,
      )
      ..close();

    // Draw highlight on top
    canvas.drawPath(highlightPath, highlightPaint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
