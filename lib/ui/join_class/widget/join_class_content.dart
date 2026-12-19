import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/model/join_code_model.dart';
import 'package:class_track/ui/join_class/view_model/join_class_cubit.dart';
import 'package:class_track/ui/join_class/view_model/join_class_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class JoinClassContent extends StatelessWidget {
  const JoinClassContent({
    super.key,
    required this.state,
    required this.onCodeChanged,
    required this.onLookUp,
    required this.onJoin,
  });

  final JoinClassEditing state;
  final ValueChanged<String> onCodeChanged;
  final VoidCallback onLookUp;
  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      StringsManager.enterClassCode,
                      style: textTheme.titleMedium?.copyWith(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: ColorsManager.Ink,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      StringsManager.askTeacherCode,
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 13.sp,
                        color: ColorsManager.Muted,
                      ),
                    ),
                    SizedBox(height: 20.h),
                    TextField(
                      onChanged: onCodeChanged,
                      enabled: !state.isJoining,
                      textAlign: TextAlign.center,
                      textCapitalization: TextCapitalization.characters,
                      maxLength: JoinClassCubit.codeLength,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp('[a-zA-Z0-9]')),
                      ],
                      style: TextStyle(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 8,
                        color: ColorsManager.Ink,
                      ),
                      decoration: InputDecoration(
                        counterText: '',
                        hintText: StringsManager.classJoinCode,
                        hintStyle: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w400,
                          letterSpacing: 0,
                          color: ColorsManager.mutedLight,
                        ),
                        filled: true,
                        fillColor: ColorsManager.white,
                        contentPadding:
                        EdgeInsets.symmetric(horizontal: 14.w, vertical: 16.h),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14.r),
                          borderSide: const BorderSide(color: ColorsManager.Line),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14.r),
                          borderSide: const BorderSide(color: ColorsManager.primaryColor),
                        ),
                        disabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14.r),
                          borderSide: const BorderSide(color: ColorsManager.Line),
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    OutlinedButton(
                      onPressed: state.canLookUp ? onLookUp : null,
                      style: OutlinedButton.styleFrom(
                        minimumSize: Size.fromHeight(44.h),
                        side: const BorderSide(color: ColorsManager.Line),
                      ),
                      child: state.isLookingUp
                          ? SizedBox(
                        width: 18.r,
                        height: 18.r,
                        child: const CircularProgressIndicator(strokeWidth: 2),
                      )
                          : Text(
                        StringsManager.next,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: ColorsManager.Ink,
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    if (state.preview != null) _ClassPreviewCard(preview: state.preview!),
                    if (state.errorMessage != null)
                      Container(
                        padding:
                        EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                        decoration: BoxDecoration(
                          color: ColorsManager.DangerBG,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Text(
                          state.errorMessage!,
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: ColorsManager.Danger,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 12.h),
            FilledButton(
              onPressed: state.canJoin ? onJoin : null,
              style: FilledButton.styleFrom(
                minimumSize: Size.fromHeight(48.h),
                backgroundColor: ColorsManager.primaryColor,
              ),
              child: state.isJoining
                  ? SizedBox(
                width: 18.r,
                height: 18.r,
                child: const CircularProgressIndicator(
                  strokeWidth: 2,
                  color: ColorsManager.white,
                ),
              )
                  : Text(
                StringsManager.joinClass,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClassPreviewCard extends StatelessWidget {
  const _ClassPreviewCard({required this.preview});

  final JoinCodeModel preview;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: ColorsManager.SuccessBG,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: ColorsManager.Success),
      ),
      child: Row(
        children: [
          Icon(
            Icons.check_circle_rounded,
            size: 22.r,
            color: ColorsManager.Success,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  preview.className,
                  style: textTheme.titleSmall?.copyWith(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: ColorsManager.Ink,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 2.h),
                Text(
                  StringsManager.teacherAndSemester(
                    preview.teacherName,
                    preview.semester,
                  ),
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 12.sp,
                    color: ColorsManager.Muted,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}