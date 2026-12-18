import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SessionLocationCard extends StatelessWidget {
  const SessionLocationCard({
    super.key,
    required this.radiusMeters,
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.isLocating,
    required this.errorMessage,
    required this.onRetry,
  });

  final int radiusMeters;
  final double? latitude;
  final double? longitude;
  final double? accuracy;
  final bool isLocating;
  final String? errorMessage;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 112.h,
          width: double.infinity,
          decoration: BoxDecoration(
            color: ColorsManager.primaryLightColor,
            borderRadius: BorderRadius.circular(14.r),
          ),
          child: CustomPaint(
            painter: _RadiusPainter(radiusMeters: radiusMeters),
          ),
        ),
        SizedBox(height: 8.h),
        _status(context),
      ],
    );
  }

  Widget _status(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final label = textTheme.bodySmall?.copyWith(
      fontSize: 11.sp,
      color: ColorsManager.Muted,
    );

    if (isLocating) {
      return Row(
        children: [
          SizedBox(
            width: 14.r,
            height: 14.r,
            child: const CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: 8.w),
          Text(StringsManager.gettingLocation, style: label),
        ],
      );
    }

    if (errorMessage != null) {
      return Row(
        children: [
          Icon(Icons.location_off_outlined,
              size: 14.r, color: ColorsManager.Danger),
          SizedBox(width: 6.w),
          Expanded(
            child: Text(
              errorMessage!,
              style: textTheme.bodySmall?.copyWith(
                fontSize: 11.sp,
                color: ColorsManager.Danger,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Icon(Icons.refresh_rounded,
                size: 18.r, color: ColorsManager.primaryColor),
          ),
        ],
      );
    }

    if (latitude == null || longitude == null) {
      return const SizedBox.shrink();
    }

    return Row(
      children: [
        Icon(Icons.location_on_outlined,
            size: 14.r, color: ColorsManager.Success),
        SizedBox(width: 6.w),
        Expanded(
          child: Text(
            '${latitude!.toStringAsFixed(4)}, ${longitude!.toStringAsFixed(4)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall?.copyWith(
              fontSize: 11.sp,
              color: ColorsManager.Muted,
            ),
          ),
        ),
        if (accuracy != null)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
            decoration: BoxDecoration(
              color: ColorsManager.SuccessBG,
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              '±${accuracy!.round()} m',
              style: textTheme.bodySmall?.copyWith(
                fontSize: 10.sp,
                fontWeight: FontWeight.w600,
                color: ColorsManager.Success,
              ),
            ),
          ),
      ],
    );
  }
}

class _RadiusPainter extends CustomPainter {
  const _RadiusPainter({required this.radiusMeters});

  final int radiusMeters;

  @override
  void paint(Canvas canvas, Size size) {
    final block = Paint()
      ..color = ColorsManager.white.withValues(alpha: 0.6)
      ..style = PaintingStyle.fill;

    final blockWidth = size.width / 3;
    final blockHeight = size.height / 2;
    for (var row = 0; row < 2; row++) {
      for (var column = 0; column < 3; column++) {
        final rect = Rect.fromLTWH(
          column * blockWidth + 3,
          row * blockHeight + 3,
          blockWidth - 6,
          blockHeight - 6,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(6)),
          block,
        );
      }
    }

    final center = Offset(size.width / 2, size.height / 2);
    final ringRadius = 26 + radiusMeters * 0.16;
    final ringRect = Rect.fromCircle(center: center, radius: ringRadius);
    final ring = Paint()
      ..color = ColorsManager.primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    const step = 0.22;
    const dash = 0.12;
    for (var angle = 0.0; angle < 6.283; angle += step) {
      canvas.drawArc(ringRect, angle, dash, false, ring);
    }

    canvas.drawCircle(center, 5, Paint()..color = ColorsManager.primaryColor);
    canvas.drawCircle(center, 2, Paint()..color = ColorsManager.white);
  }

  @override
  bool shouldRepaint(covariant _RadiusPainter oldDelegate) =>
      oldDelegate.radiusMeters != radiusMeters;
}