import 'package:class_track/core/resources/colors_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One row of the profile menu: icon, title, optional value, chevron.
class ProfileMenuTile extends StatelessWidget {
  const ProfileMenuTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.value,
    this.valueColor = ColorsManager.Muted,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final String? value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Row(
          children: [
            Icon(icon, size: 20.r, color: ColorsManager.primaryColor),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(title, style: Theme.of(context).textTheme.labelMedium),
            ),
            if (value != null) ...[
              Text(
                value!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: valueColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(width: 6.w),
            ],
            Icon(
              isRtl ? Icons.chevron_left : Icons.chevron_right,
              size: 20.r,
              color: ColorsManager.Muted,
            ),
          ],
        ),
      ),
    );
  }
}
