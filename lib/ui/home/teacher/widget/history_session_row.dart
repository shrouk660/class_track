import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/model/session_history_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HistorySessionRow extends StatelessWidget {
  const HistorySessionRow({
    super.key,
    required this.history,
    required this.onTap,
  });

  final SessionHistoryModel history;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: ColorsManager.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: ColorsManager.Line),
        ),
        child: Row(
          children: [
            Container(
              width: 40.r,
              height: 40.r,
              decoration: BoxDecoration(
                color: ColorsManager.infoChipBg,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(
                Icons.bar_chart_rounded,
                size: 20.r,
                color: ColorsManager.primaryColor,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    history.session.sessionNumber,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall?.copyWith(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: ColorsManager.Ink,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    '${history.dateLabel} · ${history.timeLabel} · '
                        '${_modeLabel(history.session.mode)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 12.sp,
                      color: ColorsManager.Muted,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Text(
              history.ratioLabel,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: ColorsManager.primaryColor,
              ),
            ),
            SizedBox(width: 4.w),
            Icon(
              isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
              size: 18.r,
              color: ColorsManager.mutedLight,
            ),
          ],
        ),
      ),
    );
  }
}
String _modeLabel(String mode) {
  switch (mode) {
    case 'quiz':
      return StringsManager.modeQuiz;
    default:
      return StringsManager.modePunchIn;
  }
}