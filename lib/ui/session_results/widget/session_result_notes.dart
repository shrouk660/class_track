import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/model/session_result_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SessionResultNotes extends StatelessWidget {
  const SessionResultNotes({super.key, required this.rejected});

  final List<SessionResultModel> rejected;

  String _noteFor(SessionResultModel result) {
    final meters =
    StringsManager.metersValue((result.distanceMeters ?? 0).round());
    final score = result.score;
    final total = result.scoreTotal;
    if (score != null && total != null && total > 0) {
      return StringsManager.resultRejectedNoteScore(
        result.studentName,
        result.scoreLabel,
        meters,
      );
    }
    return StringsManager.resultRejectedNote(result.studentName, meters);
  }

  @override
  Widget build(BuildContext context) {
    if (rejected.isEmpty) return const SizedBox.shrink();
    final textTheme = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: ColorsManager.mutedLight,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final result in rejected)
            Padding(
              padding: EdgeInsets.only(bottom: 6.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 14.r,
                    color: ColorsManager.Muted,
                  ),
                  SizedBox(width: 6.w),
                  Expanded(
                    child: Text(
                      _noteFor(result),
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 12.sp,
                        height: 1.5,
                        color: ColorsManager.Ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}