import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';

class CPDProgressRing extends StatefulWidget {
  final int completed;
  final int target;
  final String lang;

  const CPDProgressRing({
    super.key,
    required this.completed,
    required this.target,
    required this.lang,
  });

  @override
  State<CPDProgressRing> createState() => _CPDProgressRingState();
}

class _CPDProgressRingState extends State<CPDProgressRing>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return CustomPaint(
          painter: _RingPainter(
            completed: widget.completed,
            target: widget.target,
            progress: _animation.value,
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${widget.completed}/${widget.target}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.slateDeep,
                  ),
                ),
                const Text(
                  'hrs',
                  style: TextStyle(fontSize: 10, color: AppColors.slateMuted),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  final int completed;
  final int target;
  final double progress;

  _RingPainter({
    required this.completed,
    required this.target,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = 10.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (min(size.width, size.height) - strokeWidth) / 2;

    final bgPaint = Paint()
      ..color = AppColors.slateDeep.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, bgPaint);

    final sweepAngle = (completed / target) * 360 * progress;
    final fgPaint = Paint()
      ..color = AppColors.amber
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -90 * (3.14159 / 180),
      sweepAngle * (3.14159 / 180),
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}
