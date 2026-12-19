import 'dart:math' as math;

import 'package:class_track/core/resources/colors_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SessionCountdownRing extends StatefulWidget {
  const SessionCountdownRing({
    super.key,
    required this.expiresAt,
    this.startedAt,
    this.size = 132,
  });

  final DateTime? expiresAt;
  final DateTime? startedAt;
  final double size;

  @override
  State<SessionCountdownRing> createState() => _SessionCountdownRingState();
}

class _SessionCountdownRingState extends State<SessionCountdownRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _progress;
  Duration get _total {
    final started = widget.startedAt;
    final expires = widget.expiresAt;
    if (started != null && expires != null && expires.isAfter(started)) {
      return expires.difference(started);
    }
    return const Duration(seconds: 120);
  }

  Duration get _remaining {
    final expires = widget.expiresAt;
    if (expires == null) return Duration.zero;
    final left = expires.difference(DateTime.now());
    return left.isNegative ? Duration.zero : left;
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _total);
    _progress = Tween<double>(begin: 1, end: 0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.linear),
    );
    _run();
  }

  void _run() {
    final total = _total.inMilliseconds;
    final left = _remaining.inMilliseconds;
    if (total <= 0 || left <= 0) {
      _controller.value = 1;
      return;
    }
    _controller.value = 1 - (left / total);
    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant SessionCountdownRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expiresAt != widget.expiresAt) {
      _controller.stop();
      _controller.value = 0;
      _run();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final side = widget.size.r;
    return SizedBox(
      width: side,
      height: side,
      child: AnimatedBuilder(
        animation: _progress,
        builder: (context, _) {
          final left = _remaining;
          final minutes = (left.inSeconds ~/ 60).toString().padLeft(2, '0');
          final seconds = (left.inSeconds % 60).toString().padLeft(2, '0');
          return Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size.square(side),
                painter: _RingPainter(progress: _progress.value),
              ),
              Text(
                '$minutes:$seconds',
                style: TextStyle(
                  fontSize: 26.sp,
                  fontWeight: FontWeight.w700,
                  color: ColorsManager.Ink,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - 8) / 2;
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..color = ColorsManager.Line;
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..color = ColorsManager.primaryColor;
    canvas.drawCircle(center, radius, track);
    if (progress <= 0) return;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}