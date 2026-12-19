import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/core/utils/initials.dart';
import 'package:class_track/model/attendance_record_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LiveRecordTile extends StatelessWidget {
  const LiveRecordTile({super.key, required this.record});

  final AttendanceRecordModel record;

  String get _time {
    final at = record.checkedInAt;
    if (at == null) return '--:--';
    final hour = at.hour.toString().padLeft(2, '0');
    final minute = at.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isPresent = record.isPresent;
    return Container(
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
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: ColorsManager.infoChipBg,
              shape: BoxShape.circle,
            ),
            child: Text(
              initialsOf(record.studentName),
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: ColorsManager.primaryColor,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.studentName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: ColorsManager.Ink,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  '${StringsManager.idValue(record.studentId)} · ${StringsManager.metersValue(record.distanceMeters.round())} · $_time',
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 12.sp,
                    color: ColorsManager.Muted,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
            decoration: BoxDecoration(
              color: isPresent ? ColorsManager.SuccessBG : ColorsManager.absentBg,
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              isPresent
                  ? StringsManager.present
                  : StringsManager.rejected,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: isPresent ? ColorsManager.Success : ColorsManager.Danger,
              ),
            ),
          ),
        ],
      ),
    );
  }
}