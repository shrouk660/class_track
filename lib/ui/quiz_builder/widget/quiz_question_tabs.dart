import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/model/quiz_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class QuizQuestionTabs extends StatelessWidget {
  const QuizQuestionTabs({
    super.key,
    required this.questions,
    required this.currentIndex,
    required this.onSelected,
  });

  final List<QuizQuestionModel> questions;
  final int currentIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: questions.length,
        separatorBuilder: (_, __) => SizedBox(width: 8.w),
        itemBuilder: (context, index) {
          final selected = index == currentIndex;
          final done = questions[index].isComplete;
          return GestureDetector(
            onTap: () => onSelected(index),
            child: Container(
              width: 56.w,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected
                    ? ColorsManager.primaryColor
                    : (done ? ColorsManager.SuccessBG : ColorsManager.white),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: selected
                      ? ColorsManager.primaryColor
                      : ColorsManager.Line,
                ),
              ),
              child: Text(
                'Q${index + 1}',
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? ColorsManager.white
                      : (done ? ColorsManager.Success : ColorsManager.Muted),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}