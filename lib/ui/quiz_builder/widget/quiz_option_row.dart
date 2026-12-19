import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class QuizOptionRow extends StatelessWidget {
  const QuizOptionRow({
    super.key,
    required this.label,
    required this.value,
    required this.isCorrect,
    required this.enabled,
    required this.onChanged,
    required this.onSelectCorrect,
  });

  final String label;
  final String value;
  final bool isCorrect;
  final bool enabled;
  final ValueChanged<String> onChanged;
  final VoidCallback onSelectCorrect;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: enabled ? onSelectCorrect : null,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: EdgeInsetsDirectional.only(top: 12.h, end: 2.w),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              width: 24.r,
              height: 24.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCorrect ? ColorsManager.Success : ColorsManager.white,
                border: Border.all(
                  color: isCorrect ? ColorsManager.Success : ColorsManager.Line,
                  width: 1.5,
                ),
              ),
              child: isCorrect
                  ? Icon(
                Icons.check_rounded,
                size: 15.r,
                color: ColorsManager.white,
              )
                  : null,
            ),
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                initialValue: value,
                enabled: enabled,
                onChanged: onChanged,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(hintText: label),
              ),
              if (isCorrect) ...[
                SizedBox(height: 4.h),
                Text(
                  StringsManager.correct,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                    color: ColorsManager.Success,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}