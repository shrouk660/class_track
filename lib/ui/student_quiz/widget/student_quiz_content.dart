import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/ui/punch_in_screen/widget/session_countdown_ring.dart';
import 'package:class_track/ui/student_quiz/view_model/student_quiz_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StudentQuizContent extends StatelessWidget {
  const StudentQuizContent({
    super.key,
    required this.state,
    required this.onSelectAnswer,
    required this.onGoTo,
    required this.onSubmit,
  });

  final StudentQuizReady state;
  final void Function(int question, int option) onSelectAnswer;
  final ValueChanged<int> onGoTo;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final questions = state.quiz.questions;
    final question = questions[state.currentIndex];
    final selected = state.answers[question.index];
    final isLast = state.currentIndex == questions.length - 1;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 12.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                SessionCountdownRing(
                  startedAt: state.session.startedAt,
                  expiresAt: state.session.expiresAt,
                  size: 56,
                ),
                SizedBox(width: 10.w),
                Text(
                  StringsManager.timeLeft,
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: ColorsManager.Muted,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                for (var i = 0; i < questions.length; i++)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 2.w),
                      child: GestureDetector(
                        onTap: () => onGoTo(i),
                        child: Container(
                          height: 32.h,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: i == state.currentIndex
                                ? ColorsManager.primaryColor
                                : state.answers.containsKey(questions[i].index)
                                ? ColorsManager.SuccessBG
                                : ColorsManager.white,
                            borderRadius: BorderRadius.circular(8.r),
                            border: Border.all(color: ColorsManager.Line),
                          ),
                          child: Text(
                            'Q${i + 1}',
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: i == state.currentIndex
                                  ? ColorsManager.white
                                  : ColorsManager.Ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: 16.h),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.04, 0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: ListView(
                  key: ValueKey<int>(question.index),
                  children: [
                  Text(
                    question.text,
                    style: textTheme.titleMedium?.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: ColorsManager.Ink,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  for (var i = 0; i < question.options.length; i++)
                    Padding(
                      padding: EdgeInsets.only(bottom: 8.h),
                      child: GestureDetector(
                        onTap: () => onSelectAnswer(question.index, i),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 12.h,
                          ),
                          decoration: BoxDecoration(
                            color: ColorsManager.white,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                              color: selected == i
                                  ? ColorsManager.primaryColor
                                  : ColorsManager.Line,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                selected == i
                                    ? Icons.radio_button_checked
                                    : Icons.radio_button_off,
                                size: 18.r,
                                color: selected == i
                                    ? ColorsManager.primaryColor
                                    : ColorsManager.mutedLight,
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: Text(
                                  question.options[i],
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    color: ColorsManager.Ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  if (state.errorMessage != null)
                    Padding(
                      padding: EdgeInsets.only(top: 8.h),
                      child: Text(
                        state.errorMessage!,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: ColorsManager.Danger,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Row(
              children: [
                if (state.currentIndex > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => onGoTo(state.currentIndex - 1),
                      child: Text(StringsManager.backToQuestions),
                    ),
                  ),
                if (state.currentIndex > 0) SizedBox(width: 10.w),
                Expanded(
                  child: FilledButton(
                    onPressed: state.isSubmitting
                        ? null
                        : isLast
                        ? (state.isAnswered ? onSubmit : null)
                        : () => onGoTo(state.currentIndex + 1),
                    style: FilledButton.styleFrom(
                      minimumSize: Size.fromHeight(46.h),
                      backgroundColor: ColorsManager.primaryColor,
                    ),
                    child: state.isSubmitting
                        ? SizedBox(
                      width: 18.r,
                      height: 18.r,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: ColorsManager.white,
                      ),
                    )
                        : Text(
                      isLast
                          ? StringsManager.submitQuiz
                          : StringsManager.next,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class StudentQuizResult extends StatelessWidget {
  const StudentQuizResult({super.key, this.score, this.total});

  final int? score;
  final int? total;
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasScore = score != null && total != null;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            Container(
              padding: EdgeInsets.all(18.w),
              decoration: BoxDecoration(
                color: ColorsManager.SuccessBG,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: ColorsManager.Success),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    size: 34.r,
                    color: ColorsManager.Success,
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    StringsManager.quizSubmitted,
                    textAlign: TextAlign.center,
                    style: textTheme.titleMedium?.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: ColorsManager.Ink,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    hasScore
                        ? StringsManager.scoreOutOf(score!, total!)
                        : StringsManager.scorePending,
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 12.sp,
                      color: ColorsManager.Muted,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: FilledButton.styleFrom(
                minimumSize: Size.fromHeight(48.h),
                backgroundColor: ColorsManager.primaryColor,
              ),
              child: Text(
                StringsManager.backToHome,
                style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}