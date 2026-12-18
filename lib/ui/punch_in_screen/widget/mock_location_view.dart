import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MockLocationView extends StatelessWidget {
  const MockLocationView({
    super.key,
    required this.distanceMeters,
    required this.allowedMeters,
    required this.onBack,
  });

  final double distanceMeters;
  final int allowedMeters;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: 12.h),
            Icon(
              Icons.warning_amber_rounded,
              size: 40.r,
              color: ColorsManager.Danger,
            ),
            SizedBox(height: 12.h),
            Text(
              StringsManager.mockDetected,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: ColorsManager.Ink,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              StringsManager.mockDetectedBody,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 13.sp,
                color: ColorsManager.Muted,
              ),
            ),
            SizedBox(height: 16.h),
            Container(
              padding: EdgeInsets.all(14.w),
              decoration: BoxDecoration(
                color: ColorsManager.white,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: ColorsManager.Line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    StringsManager.mockFix1,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: ColorsManager.Muted,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    StringsManager.mockFix2,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: ColorsManager.Muted,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    StringsManager.mockFix3,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: ColorsManager.Muted,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: Text(
                    StringsManager.statusLabel,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: ColorsManager.Muted,
                    ),
                  ),
                ),
                Text(
                  StringsManager.rejected,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: ColorsManager.Danger,
                  ),
                ),
              ],
            ),
            SizedBox(height: 6.h),
            Text(
              StringsManager.distanceAllowedValue(
                distanceMeters.round().toString(),
                allowedMeters.toString(),
              ),
              style: TextStyle(
                fontSize: 12.sp,
                color: ColorsManager.Muted,
              ),
            ),
            SizedBox(height: 10.h),
            Text(
              StringsManager.mockFlagNote,
              style: TextStyle(
                fontSize: 11.sp,
                color: ColorsManager.mutedLight,
              ),
            ),
            SizedBox(height: 16.h),
            FilledButton(
              onPressed: onBack,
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