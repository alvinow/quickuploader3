import 'package:flutter/material.dart';

class CheckerboardBackground extends StatelessWidget {
  final Widget child;
  final double squareSize;
  final Color lightColor;
  final Color darkColor;

  const CheckerboardBackground({
    Key? key,
    required this.child,
    this.squareSize = 20.0,
    this.lightColor = const Color(0xFFFFFFFF),
    this.darkColor = const Color(0xFFE0E0E0),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: ClipRect(
        child: CustomPaint(
          painter: CheckerboardPainter(
            squareSize: squareSize,
            lightColor: lightColor,
            darkColor: darkColor,
          ),
          child: child,
        ),
      ),
    );
  }
}

class CheckerboardPainter extends CustomPainter {
  final double squareSize;
  final Color lightColor;
  final Color darkColor;

  CheckerboardPainter({
    required this.squareSize,
    required this.lightColor,
    required this.darkColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final lightPaint = Paint()
      ..color = lightColor
      ..style = PaintingStyle.fill;

    final darkPaint = Paint()
      ..color = darkColor
      ..style = PaintingStyle.fill;

    final int horizontalSquares = (size.width / squareSize).ceil();
    final int verticalSquares = (size.height / squareSize).ceil();

    for (int x = 0; x < horizontalSquares; x++) {
      for (int y = 0; y < verticalSquares; y++) {
        final bool isLightSquare = (x + y) % 2 == 0;
        final paint = isLightSquare ? lightPaint : darkPaint;

        final rect = Rect.fromLTWH(
          x * squareSize,
          y * squareSize,
          squareSize,
          squareSize,
        );

        canvas.drawRect(rect, paint);
      }
    }
  }

  @override
  bool shouldRepaint(CheckerboardPainter oldDelegate) {
    return squareSize != oldDelegate.squareSize ||
        lightColor != oldDelegate.lightColor ||
        darkColor != oldDelegate.darkColor;
  }
}