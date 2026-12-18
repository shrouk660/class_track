import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LocationPermissionView extends StatelessWidget {
  const LocationPermissionView({
    super.key,
    required this.permanent,
    required this.onAllow,
    required this.onOpenSettings,
    required this.onBack,
  });

  final bool permanent;
  final VoidCallback onAllow;
  final VoidCallback onOpenSettings;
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
              Icons.location_on_outlined,
              size: 40.r,
              color: ColorsManager.primaryColor,
            ),
            SizedBox(height: 12.h),
            Text(
              StringsManager.allowLocationAccess,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: ColorsManager.Ink,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              StringsManager.locationExplain,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 13.sp,
                color: ColorsManager.Muted,
              ),
            ),
            SizedBox(height: 16.h),
            _Point(text: StringsManager.locationPoint1),
            _Point(text: StringsManager.locationPoint2),
            _Point(text: StringsManager.locationPoint3),
            if (permanent) ...[
              SizedBox(height: 12.h),
              Text(
                StringsManager.errorLocationDenied,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: ColorsManager.Danger,
                ),
              ),
            ],
            const Spacer(),
            FilledButton(
              onPressed: permanent ? onOpenSettings : onAllow,
              style: FilledButton.styleFrom(
                minimumSize: Size.fromHeight(50.h),
                backgroundColor: ColorsManager.primaryColor,
              ),
              child: Text(
                permanent ? StringsManager.openSettings : StringsManager.allowWhileUsing,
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
                StringsManager.notNow,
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

class _Point extends StatelessWidget {
  const _Point({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.check_circle_outline_rounded,
            size: 16.r,
            color: ColorsManager.Success,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12.sp,
                color: ColorsManager.Muted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}