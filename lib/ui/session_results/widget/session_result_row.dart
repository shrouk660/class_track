import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/model/session_result_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SessionResultRow extends StatelessWidget {
  const SessionResultRow({super.key, required this.result});

  final SessionResultModel result;

  String get _distance {
    final meters = result.distanceMeters;
    if (meters == null) return '—';
    return StringsManager.metersValue(meters.round());
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: ColorsManager.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: ColorsManager.Line),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              result.studentName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleSmall?.copyWith(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: ColorsManager.Ink,
              ),
            ),
          ),
          SizedBox(width: 6.w),
          Expanded(
            flex: 2,
            child: Text(
              _distance,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(
                fontSize: 12.sp,
                color: ColorsManager.Muted,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              result.scoreLabel,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: ColorsManager.Ink,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: _StatusPill(result: result),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.result});

  final SessionResultModel result;

  String get _label {
    if (result.isPresent) return StringsManager.present;
    if (result.isRejected) return StringsManager.rejected;
    return StringsManager.absent;
  }

  Color get _background {
    if (result.isPresent) return ColorsManager.SuccessBG;
    if (result.isRejected) return ColorsManager.DangerBG;
    return ColorsManager.absentBg;
  }

  Color get _foreground {
    if (result.isPresent) return ColorsManager.Success;
    if (result.isRejected) return ColorsManager.Danger;
    return ColorsManager.Muted;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        _label,
        style: TextStyle(
          fontSize: 11.sp,
          fontWeight: FontWeight.w600,
          color: _foreground,
        ),
      ),
    );
  }
}