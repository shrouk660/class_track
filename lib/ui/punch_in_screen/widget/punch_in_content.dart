import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/model/attendance_record_model.dart';
import 'package:class_track/model/session_status_model.dart';
import 'package:class_track/ui/punch_in_screen/widget/session_countdown_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PunchInContent extends StatelessWidget {
  const PunchInContent({
    super.key,
    required this.session,
    required this.isLocating,
    required this.onPunchIn,
  });

  final SessionStatusModel session;
  final bool isLocating;
  final VoidCallback onPunchIn;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: ColorsManager.white,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: ColorsManager.Line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    session.className,
                    style: textTheme.titleMedium?.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: ColorsManager.Ink,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    session.sessionNumber,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 12.sp,
                      color: ColorsManager.Muted,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Row(
                    children: [
                      Icon(
                        Icons.timer_outlined,
                        size: 16.r,
                        color: ColorsManager.primaryColor,
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        StringsManager.closesAt,
                        style: textTheme.bodySmall?.copyWith(
                          fontSize: 12.sp,
                          color: ColorsManager.Muted,
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        _timeLabel(session.expiresAt),
                        style: textTheme.bodySmall?.copyWith(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          color: ColorsManager.Ink,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 18.h),
            Center(
              child: SessionCountdownRing(
                startedAt: session.startedAt,
                expiresAt: session.expiresAt,
              ),
            ),
            SizedBox(height: 14.h),
            Text(
              StringsManager.checkLocationToPunch,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 13.sp,
                color: ColorsManager.Muted,
              ),
            ),
            const Spacer(),
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                boxShadow: [
                  BoxShadow(
                    color: ColorsManager.primaryColor.withValues(
                      alpha: isLocating ? 0.10 : 0.30,
                    ),
                    blurRadius: isLocating ? 4 : 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: FilledButton(
                onPressed: isLocating ? null : onPunchIn,
                style: FilledButton.styleFrom(
                  minimumSize: Size.fromHeight(50.h),
                  backgroundColor: ColorsManager.primaryColor,
                ),
                child: isLocating
                    ? SizedBox(
                  width: 18.r,
                  height: 18.r,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2,
                    color: ColorsManager.white,
                  ),
                )
                    : Text(
                  StringsManager.punchIn,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              StringsManager.serverVerifiedNote,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11.sp,
                color: ColorsManager.mutedLight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _timeLabel(DateTime? at) {
  if (at == null) return '--:--';
  final hour = at.hour.toString().padLeft(2, '0');
  final minute = at.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

class PunchInResult extends StatelessWidget {
  const PunchInResult({
    super.key,
    this.accepted = false,
    this.distanceMeters = 0,
    this.allowedMeters = 0,
    this.reason,
    this.expired = false,
    this.failed,
  });

  final bool accepted;
  final double distanceMeters;
  final int allowedMeters;
  final String? reason;
  final bool expired;
  final String? failed;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isError = expired || failed != null || !accepted;
    final color = accepted ? ColorsManager.Success : ColorsManager.Danger;
    final background =
    accepted ? ColorsManager.SuccessBG : ColorsManager.DangerBG;
    final title = expired
        ? StringsManager.sessionExpired
        : failed ??
        (accepted
            ? StringsManager.markedPresent
            : StringsManager.outsideArea);
    final hint = expired
        ? StringsManager.sessionExpiredHint
        : failed != null
        ? null
        : accepted
        ? StringsManager.locationVerifiedDistance(
      distanceMeters.round().toString(),
    )
        : '${reason ?? StringsManager.outsideAreaHint}\n'
        '${StringsManager.yourDistance}: '
        '${distanceMeters.round()} m / $allowedMeters m';

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            Container(
              padding: EdgeInsets.all(18.w),
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: color),
              ),
              child: Column(
                children: [
                  Icon(
                    accepted
                        ? Icons.check_circle_rounded
                        : isError
                        ? Icons.cancel_rounded
                        : Icons.info_outline_rounded,
                    size: 34.r,
                    color: color,
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: textTheme.titleMedium?.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: ColorsManager.Ink,
                    ),
                  ),
                  if (hint != null) ...[
                    SizedBox(height: 6.h),
                    Text(
                      hint,
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 12.sp,
                        color: ColorsManager.Muted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Spacer(),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(accepted),
              style: FilledButton.styleFrom(
                minimumSize: Size.fromHeight(48.h),
                backgroundColor: ColorsManager.primaryColor,
              ),
              child: Text(
                StringsManager.backToHome,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PunchInAlreadyRecordedView extends StatelessWidget {
  const PunchInAlreadyRecordedView({
    super.key,
    required this.record,
    required this.allowedMeters,
  });

  final AttendanceRecordModel record;
  final int allowedMeters;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final present = record.isPresent;
    final color = present ? ColorsManager.Success : ColorsManager.Danger;
    final background = present ? ColorsManager.SuccessBG : ColorsManager.DangerBG;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            Container(
              padding: EdgeInsets.all(18.w),
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: color),
              ),
              child: Column(
                children: [
                  Icon(
                    present ? Icons.check_circle_rounded : Icons.info_outline_rounded,
                    size: 34.r,
                    color: color,
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    StringsManager.reasonDuplicate,
                    textAlign: TextAlign.center,
                    style: textTheme.titleMedium?.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: ColorsManager.Ink,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    present ? StringsManager.present : StringsManager.rejected,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    StringsManager.distanceAllowedValue(
                      record.distanceMeters.round().toString(),
                      allowedMeters.toString(),
                    ),
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 12.sp,
                      color: ColorsManager.Muted,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(present),
              style: FilledButton.styleFrom(
                minimumSize: Size.fromHeight(48.h),
                backgroundColor: ColorsManager.primaryColor,
              ),
              child: Text(
                StringsManager.backToHome,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
class PunchInWeakSignalView extends StatelessWidget {
  const PunchInWeakSignalView({
    super.key,
    required this.accuracyMeters,
    required this.radiusMeters,
    required this.onRetry,
    required this.onBack,
  });

  final double accuracyMeters;
  final int radiusMeters;
  final VoidCallback onRetry;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            Icon(
              Icons.gps_off_rounded,
              size: 40.r,
              color: ColorsManager.Muted,
            ),
            SizedBox(height: 12.h),
            Text(
              StringsManager.weakSignal,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                fontSize: 17.sp,
                fontWeight: FontWeight.w700,
                color: ColorsManager.Ink,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              StringsManager.reasonLowAccuracy(accuracyMeters.round()),
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(
                fontSize: 12.sp,
                color: ColorsManager.Muted,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              StringsManager.distanceAllowedValue(
                accuracyMeters.round().toString(),
                radiusMeters.toString(),
              ),
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(
                fontSize: 12.sp,
                color: ColorsManager.Muted,
              ),
            ),
            const Spacer(),
            FilledButton(
              onPressed: onRetry,
              style: FilledButton.styleFrom(
                minimumSize: Size.fromHeight(48.h),
                backgroundColor: ColorsManager.primaryColor,
              ),
              child: Text(
                StringsManager.tryAgain,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SizedBox(height: 6.h),
            TextButton(
              onPressed: onBack,
              child: Text(
                StringsManager.backToHome,
                style: TextStyle(
                  fontSize: 13.sp,
                  color: ColorsManager.Muted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}