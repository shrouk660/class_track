import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SessionClosedView extends StatelessWidget {
  const SessionClosedView({super.key, required this.onBack});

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
              Icons.schedule_rounded,
              size: 40.r,
              color: ColorsManager.Muted,
            ),
            SizedBox(height: 12.h),
            Text(
              StringsManager.sessionExpired,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: ColorsManager.Ink,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              StringsManager.sessionExpiredHint,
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
              child: Row(
                children: [
                  Icon(
                    Icons.timer_off_outlined,
                    size: 16.r,
                    color: ColorsManager.Muted,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      StringsManager.reasonExpired,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: ColorsManager.Muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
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