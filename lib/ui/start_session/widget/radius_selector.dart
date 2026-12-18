import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RadiusSelector extends StatelessWidget {
  const RadiusSelector({
    super.key,
    required this.selectedMeters,
    required this.onChanged,
  });

  static const List<int> options = [25, 50, 100, 200];

  final int selectedMeters;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              StringsManager.allowedRadius,
              style: textTheme.titleSmall?.copyWith(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: ColorsManager.Ink,
              ),
            ),
            const Spacer(),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: ColorsManager.primaryLightColor,
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                StringsManager.metersValue(selectedMeters),
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  color: ColorsManager.primaryColor,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 10.h),
        Row(
          children: [
            for (var i = 0; i < options.length; i++) ...[
              if (i > 0) SizedBox(width: 8.w),
              Expanded(child: _chip(context, options[i])),
            ],
          ],
        ),
      ],
    );
  }

  Widget _chip(BuildContext context, int meters) {
    final isSelected = meters == selectedMeters;
    return GestureDetector(
      onTap: () => onChanged(meters),
      child: Container(
        height: 38.h,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? ColorsManager.primaryColor : ColorsManager.white,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(
            color: isSelected ? ColorsManager.primaryColor : ColorsManager.Line,
          ),
        ),
        child: Text(
          StringsManager.metersValue(meters),
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: isSelected ? ColorsManager.white : ColorsManager.Ink,
          ),
        ),
      ),
    );
  }
}