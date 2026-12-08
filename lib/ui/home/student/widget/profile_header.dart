import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/core/utils/initials.dart';
import 'package:class_track/model/user_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Avatar (initials) + name + email + role/ID chips.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key, required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        CircleAvatar(
          radius: 42.r,
          backgroundColor: ColorsManager.primaryColor,
          child: Text(
            initialsOf(user.name),
            style: textTheme.headlineMedium?.copyWith(
              fontSize: 28.sp,
              color: ColorsManager.white,
            ),
          ),
        ),
        SizedBox(height: 12.h),
        Text(
          user.name,
          textAlign: TextAlign.center,
          style: textTheme.titleLarge?.copyWith(
            fontSize: 22.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 4.h),
        Text(user.email, style: textTheme.bodySmall?.copyWith(fontSize: 13.sp)),
        SizedBox(height: 10.h),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8.w,
          runSpacing: 6.h,
          children: [
            _Chip(
              label: StringsManager.student,
              icon: Icons.person_outline_rounded,
              background: ColorsManager.primaryLightColor,
              foreground: ColorsManager.primaryColor,
            ),
            _Chip(
              label: StringsManager.studentIdValue(user.id),
              background: ColorsManager.BackgroundColor,
              foreground: ColorsManager.Muted,
            ),
          ],
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.background,
    required this.foreground,
    this.icon,
  });

  final String label;
  final IconData? icon;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14.r, color: foreground),
            SizedBox(width: 4.w),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}
