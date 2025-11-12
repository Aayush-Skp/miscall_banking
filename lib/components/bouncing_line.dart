import 'dart:math';
import 'package:flutter/material.dart';

class BouncingLine extends StatefulWidget {
  const BouncingLine({super.key});

  @override
  State<BouncingLine> createState() => _BouncingLineState();
}

class _BouncingLineState extends State<BouncingLine>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _position;
  // bool _movingForward = true;
  Color _lineColor = Colors.blue;

  final List<Color> _colors = [
    Colors.blue,
    Colors.purple,
    Colors.orange,
    Colors.green,
    Colors.red,
  ];

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _position = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.reverse ||
          status == AnimationStatus.forward) {
        setState(() {
          _lineColor = _colors[Random().nextInt(_colors.length)];
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          width: constraints.maxWidth,
          height: 10,
          margin: const EdgeInsets.all(0),
          child: AnimatedBuilder(
            animation: _position,
            builder: (context, _) {
              final x = _position.value * (constraints.maxWidth - 60);
              return CustomPaint(
                painter: _LinePainter(x, _lineColor),
              );
            },
          ),
        );
      },
    );
  }
}

class _LinePainter extends CustomPainter {
  final double x;
  final Color color;
  _LinePainter(this.x, this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
        Offset(x, size.height / 2), Offset(x + 60, size.height / 2), paint);
  }

  @override
  bool shouldRepaint(covariant _LinePainter oldDelegate) =>
      oldDelegate.x != x || oldDelegate.color != color;
}
