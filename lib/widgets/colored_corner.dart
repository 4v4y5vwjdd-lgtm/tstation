import 'package:flutter/material.dart';
import 'dart:math' as math;

class ColoredCorner extends StatelessWidget {
  final Color color;
  final double size;
  final Widget child;
  final Widget content;

  /// Corner badge;
  /// Currently used for `加碼` deals
  const ColoredCorner({
    super.key,
    required this.color,
    this.size = 50,
    required this.child,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        Positioned(
          top: 0,
          left: 0,
          child: CustomPaint(
            painter: _TrianglePainter(color),
            size: Size(size, size),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          child: SizedBox(
            width: size / 1.5,
            height: size / 1.5,
            child: Center(
              child: Transform.rotate(
                angle: -math.pi / 4,
                child: content,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TrianglePainter extends CustomPainter {
  final Color color;

  _TrianglePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_TrianglePainter oldDelegate) => false;
}
