import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/ui/home/teacher/widget/teacher_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class JoinCodeCard extends StatelessWidget {
  const JoinCodeCard({
    super.key,
    required this.joinCode,
    required this.onRegenerate,
  });

  final String joinCode;
  final VoidCallback onRegenerate;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: joinCode));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(StringsManager.copied)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return TeacherCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            StringsManager.joinCode,
            style: textTheme.labelMedium?.copyWith(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: ColorsManager.Ink,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            StringsManager.joinCodeAuto,
            style: textTheme.bodySmall?.copyWith(
              fontSize: 11.sp,
              color: ColorsManager.mutedLight,
            ),
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              Expanded(
                child: Text(
                  joinCode,
                  style: textTheme.titleLarge?.copyWith(
                    fontSize: 26.sp,
                    fontWeight: FontWeight.w700,
                    color: ColorsManager.primaryColor,
                    letterSpacing: 6,
                  ),
                ),
              ),
              IconButton(
                onPressed: onRegenerate,
                icon: Icon(
                  Icons.refresh_rounded,
                  size: 20.r,
                  color: ColorsManager.Muted,
                ),
              ),
              IconButton(
                onPressed: () => _copy(context),
                icon: Icon(
                  Icons.copy_rounded,
                  size: 20.r,
                  color: ColorsManager.primaryColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            StringsManager.joinCodeHint,
            style: textTheme.bodySmall?.copyWith(
              fontSize: 12.sp,
              color: ColorsManager.Muted,
            ),
          ),
        ],
      ),
    );
  }
}
