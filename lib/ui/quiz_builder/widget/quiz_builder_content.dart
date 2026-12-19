import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/ui/auth/widget/error_banner.dart';
import 'package:class_track/ui/auth/widget/loading_child.dart';
import 'package:class_track/ui/quiz_builder/widget/quiz_question_form.dart';
import 'package:class_track/ui/quiz_builder/widget/quiz_question_tabs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../view_model/quiz_builder_cubit.dart';
import '../view_model/quiz_builder_state.dart';

class QuizBuilderContent extends StatelessWidget {
  const QuizBuilderContent({super.key, required this.state});

  final QuizBuilderEditing state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<QuizBuilderCubit>();
    final index = state.currentIndex;
    final busy = state.isScanning || state.isSaving;
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                OutlinedButton.icon(
                  onPressed: busy ? null : cubit.scanSheet,
                  icon: state.isScanning
                      ? SizedBox(
                    width: 16.r,
                    height: 16.r,
                    child: const CircularProgressIndicator(strokeWidth: 2),
                  )
                      : Icon(Icons.document_scanner_outlined, size: 18.r),
                  label: Text(
                    state.isScanning
                        ? StringsManager.ocrReading
                        : StringsManager.scanQuizSheet,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  StringsManager.ocrReviewNote,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 11.sp,
                    color: ColorsManager.Muted,
                  ),
                ),
                SizedBox(height: 14.h),
                QuizQuestionTabs(
                  questions: state.questions,
                  currentIndex: index,
                  onSelected: cubit.selectQuestion,
                ),
                SizedBox(height: 14.h),
                QuizQuestionForm(
                  key: ValueKey('quiz-question-$index-${state.scanVersion}'),
                  index: index,
                  total: state.questions.length,
                  question: state.current,
                  completedCount: state.completedCount,
                  isFirst: state.isFirst,
                  isLast: state.isLast,
                  enabled: !busy,
                  onTextChanged: cubit.updateText,
                  onOptionChanged: cubit.updateOption,
                  onSelectCorrect: cubit.selectCorrect,
                  onPrevious: cubit.previous,
                  onNext: cubit.next,
                ),
                if (state.errorMessage != null) ...[
                  SizedBox(height: 12.h),
                  ErrorBanner(message: state.errorMessage!),
                ],
              ],
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
            child: SizedBox(
              width: double.infinity,
              height: 52.h,
              child: ElevatedButton(
                onPressed: state.isComplete && !busy ? cubit.save : null,
                child: ButtonChild(
                  text: StringsManager.saveQuiz,
                  loading: state.isSaving,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}