import 'package:flutter/material.dart';

class CostumDottedLinePainter extends CustomPainter {
  final Color color;
  final double dotSpacing;

  CostumDottedLinePainter({
    required this.color,
    this.dotSpacing = 5.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..color = color
      ..strokeWidth = 4 // Increase the stroke width to make dots bolder
      ..strokeCap = StrokeCap.round;

    double startX = 0.0;
    double endX = size.width;

    while (startX < endX) {
      canvas.drawCircle(Offset(startX, size.height / 2), 2,
          paint); // Increase the radius to make dots bolder
      startX += dotSpacing * 2;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return false;
  }
}
