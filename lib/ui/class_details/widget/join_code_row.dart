import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class JoinCodeRow extends StatelessWidget {
  const JoinCodeRow({super.key, required this.joinCode});

  final String joinCode;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: ColorsManager.infoChipBg,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Text(
            StringsManager.joinCode,
            style: textTheme.bodySmall?.copyWith(
              fontSize: 12.sp,
              color: ColorsManager.Muted,
            ),
          ),
          SizedBox(width: 10.w),
          Text(
            joinCode,
            style: textTheme.labelMedium?.copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
              color: ColorsManager.primaryColor,
              letterSpacing: 1.2,
            ),
          ),
          const Spacer(),
          InkWell(
            onTap: () async {
              await Clipboard.setData(ClipboardData(text: joinCode));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(StringsManager.copied)),
              );
            },
            child: Icon(
              Icons.copy_rounded,
              size: 16.r,
              color: ColorsManager.primaryColor,
            ),
          ),
        ],
      ),
    );
  }
}