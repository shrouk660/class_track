import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/model/quiz_model.dart';

import 'package:class_track/ui/home/teacher/widget/teacher_card.dart';
import 'package:class_track/ui/quiz_builder/widget/quiz_option_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class QuizQuestionForm extends StatelessWidget {
  const QuizQuestionForm({
    super.key,
    required this.index,
    required this.total,
    required this.question,
    required this.completedCount,
    required this.isFirst,
    required this.isLast,
    required this.enabled,
    required this.onTextChanged,
    required this.onOptionChanged,
    required this.onSelectCorrect,
    required this.onPrevious,
    required this.onNext,
  });

  final int index;
  final int total;
  final QuizQuestionModel question;
  final int completedCount;
  final bool isFirst;
  final bool isLast;
  final bool enabled;
  final ValueChanged<String> onTextChanged;
  final void Function(int index, String value) onOptionChanged;
  final ValueChanged<int> onSelectCorrect;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${StringsManager.questionLabel} ${index + 1} '
              '${StringsManager.ofTotal} $total',
          style: textTheme.labelMedium?.copyWith(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: ColorsManager.Muted,
          ),
        ),
        SizedBox(height: 8.h),
        TeacherCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                initialValue: question.text,
                enabled: enabled,
                onChanged: onTextChanged,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: StringsManager.questionText,
                ),
              ),
              SizedBox(height: 14.h),
              for (var i = 0; i < QuizQuestionModel.optionCount; i++) ...[
                QuizOptionRow(
                  label: '${StringsManager.optionLabel} ${i + 1}',
                  value: question.options[i],
                  isCorrect: question.correctIndex == i,
                  enabled: enabled,
                  onChanged: (value) => onOptionChanged(i, value),
                  onSelectCorrect: () => onSelectCorrect(i),
                ),
                if (i < QuizQuestionModel.optionCount - 1) SizedBox(height: 10.h),
              ],
            ],
          ),
        ),
        SizedBox(height: 14.h),
        Row(
          children: [
            Icon(
              completedCount == total
                  ? Icons.check_circle_rounded
                  : Icons.pending_outlined,
              size: 16.r,
              color: completedCount == total
                  ? ColorsManager.Success
                  : ColorsManager.Muted,
            ),
            SizedBox(width: 6.w),
            Text(
              '$completedCount ${StringsManager.ofTotal} $total '
                  '${StringsManager.quizReady}',
              style: textTheme.bodySmall?.copyWith(
                fontSize: 12.sp,
                color: ColorsManager.Muted,
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 46.h,
                child: OutlinedButton(
                  onPressed: isFirst || !enabled ? null : onPrevious,
                  child: Text(StringsManager.previous),
                ),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: SizedBox(
                height: 46.h,
                child: ElevatedButton(
                  onPressed: isLast || !enabled ? null : onNext,
                  child: Text(StringsManager.nextQuestion),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}