import 'package:class_track/core/resources/colors_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SessionCountdown extends StatelessWidget {
  const SessionCountdown({
    super.key,
    required this.remainingSeconds,
    required this.durationSeconds,
  });

  final int remainingSeconds;
  final int durationSeconds;

  String get _clock {
    final minutes = (remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (remainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final progress = durationSeconds <= 0
        ? 0.0
        : (remainingSeconds / durationSeconds).clamp(0.0, 1.0).toDouble();
    return SizedBox(
      width: 168.r,
      height: 168.r,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 168.r,
            height: 168.r,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 8.w,
              backgroundColor: ColorsManager.Line,
              color: remainingSeconds == 0
                  ? ColorsManager.Muted
                  : ColorsManager.primaryColor,
            ),
          ),
          Text(
            _clock,
            style: TextStyle(
              fontSize: 40.sp,
              fontWeight: FontWeight.w700,
              color: ColorsManager.Ink,
            ),
          ),
        ],
      ),
    );
  }
}