import 'package:flutter/material.dart';

class VectorSignaturePainter extends CustomPainter {
  final String pathData;
  final Color color;
  final double strokeWidth;

  VectorSignaturePainter({
    required this.pathData,
    required this.color,
    this.strokeWidth = 1.5,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (pathData.isEmpty) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final segments = pathData.split(' ').where((s) => s.isNotEmpty).toList();
    if (segments.isEmpty) return;

    // 1. First pass: find the actual bounding box of the normalized coordinates
    double minX = double.infinity;
    double minY = double.infinity;
    double maxX = double.negativeInfinity;
    double maxY = double.negativeInfinity;

    for (var i = 0; i < segments.length; i++) {
      final s = segments[i];
      if (s == 'M' || s == 'L') {
        final x = double.tryParse(segments[i + 1]) ?? 0;
        final y = double.tryParse(segments[i + 2]) ?? 0;
        if (x < minX) minX = x;
        if (y < minY) minY = y;
        if (x > maxX) maxX = x;
        if (y > maxY) maxY = y;
        i += 2;
      } else if (s == 'Q') {
        final x1 = double.tryParse(segments[i + 1]) ?? 0;
        final y1 = double.tryParse(segments[i + 2]) ?? 0;
        final x2 = double.tryParse(segments[i + 3]) ?? 0;
        final y2 = double.tryParse(segments[i + 4]) ?? 0;
        if (x1 < minX) minX = x1;
        if (y1 < minY) minY = y1;
        if (x1 > maxX) maxX = x1;
        if (y1 > maxY) maxY = y1;
        if (x2 < minX) minX = x2;
        if (y2 < minY) minY = y2;
        if (x2 > maxX) maxX = x2;
        if (y2 > maxY) maxY = y2;
        i += 4;
      }
    }

    if (minX == double.infinity) return;

    final pathWidth = maxX - minX;
    final pathHeight = maxY - minY;

    final double scale;
    if (pathWidth == 0 && pathHeight == 0) {
      scale = 1.0;
    } else if (pathWidth == 0) {
      scale = size.height / pathHeight;
    } else if (pathHeight == 0) {
      scale = size.width / pathWidth;
    } else {
      scale = size.width / pathWidth < size.height / pathHeight
          ? size.width / pathWidth
          : size.height / pathHeight;
    }

    // 3. Center the path (un-flip Y: path data was Y-flipped for PDF coords)
    final double offsetX = (size.width - pathWidth * scale) / 2 - minX * scale;
    final double offsetY =
        (size.height + pathHeight * scale) / 2 + minY * scale;

    final path = Path();
    try {
      int i = 0;
      while (i < segments.length) {
        final segment = segments[i];
        if (segment == 'M') {
          if (i + 2 < segments.length) {
            final x = double.tryParse(segments[i + 1]) ?? 0;
            final y = double.tryParse(segments[i + 2]) ?? 0;
            path.moveTo(x * scale + offsetX, -y * scale + offsetY);
            i += 3;
          } else {
            i++;
          }
        } else if (segment == 'L') {
          if (i + 2 < segments.length) {
            final x = double.tryParse(segments[i + 1]) ?? 0;
            final y = double.tryParse(segments[i + 2]) ?? 0;
            path.lineTo(x * scale + offsetX, -y * scale + offsetY);
            i += 3;
          } else {
            i++;
          }
        } else if (segment == 'Q') {
          if (i + 4 < segments.length) {
            final x1 = double.tryParse(segments[i + 1]) ?? 0;
            final y1 = double.tryParse(segments[i + 2]) ?? 0;
            final x2 = double.tryParse(segments[i + 3]) ?? 0;
            final y2 = double.tryParse(segments[i + 4]) ?? 0;
            path.quadraticBezierTo(
              x1 * scale + offsetX,
              -y1 * scale + offsetY,
              x2 * scale + offsetX,
              -y2 * scale + offsetY,
            );
            i += 5;
          } else {
            i++;
          }
        } else {
          i++;
        }
      }
      canvas.drawPath(path, paint);
    } catch (e) {
      debugPrint('Error painting vector signature: $e');
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class VectorSignatureView extends StatelessWidget {
  final String pathData;
  final Color? color;
  final double? strokeWidth;
  final EdgeInsets padding;

  const VectorSignatureView({
    super.key,
    required this.pathData,
    this.color,
    this.strokeWidth,
    this.padding = const EdgeInsets.all(8),
  });

  @override
  Widget build(BuildContext context) {
    Color actualColor = color ?? Colors.black;
    String actualPath = pathData;

    if (pathData.startsWith('C:')) {
      final parts = pathData.split(':');
      if (parts.length >= 3) {
        final colorHex = parts[1];
        try {
          actualColor = Color(int.parse(colorHex, radix: 16));
        } catch (_) {}
        actualPath = parts.sublist(2).join(':');
      }
    }

    return Padding(
      padding: padding,
      child: CustomPaint(
        size: Size.infinite,
        painter: VectorSignaturePainter(
          pathData: actualPath,
          color: actualColor,
          strokeWidth: strokeWidth ?? 1.5,
        ),
      ),
    );
  }
}
