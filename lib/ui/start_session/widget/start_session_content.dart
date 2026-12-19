import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/model/attendance_session_model.dart';
import 'package:class_track/model/class_model.dart';
import 'package:class_track/ui/auth/widget/error_banner.dart';
import 'package:class_track/ui/auth/widget/loading_child.dart';
import 'package:class_track/ui/start_session/widget/attendance_mode_card.dart';
import 'package:class_track/ui/start_session/widget/mock_location_row.dart';
import 'package:class_track/ui/start_session/widget/radius_selector.dart';
import 'package:class_track/ui/start_session/widget/session_duration_row.dart';
import 'package:class_track/ui/start_session/widget/session_location_card.dart';
import 'package:class_track/ui/start_session/widget/start_session_class_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../view_model/start_session_state.dart';

class StartSessionContent extends StatelessWidget {
  const StartSessionContent({
    super.key,
    required this.classModel,
    required this.state,
    required this.onModeChanged,
    required this.onRadiusChanged,
    required this.onDetectMockChanged,
    required this.onRefreshLocation,
    required this.onStart,
  });

  final ClassModel classModel;
  final StartSessionReady state;
  final ValueChanged<AttendanceMode> onModeChanged;
  final ValueChanged<int> onRadiusChanged;
  final ValueChanged<bool> onDetectMockChanged;
  final VoidCallback onRefreshLocation;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StartSessionClassCard(classModel: classModel),
                SizedBox(height: 16.h),
                _SectionLabel(StringsManager.attendanceMode),
                SizedBox(height: 10.h),
                Row(
                  children: [
                    Expanded(
                      child: AttendanceModeCard(
                        icon: Icons.touch_app_outlined,
                        title: StringsManager.modePunchIn,
                        subtitle: StringsManager.modePunchInSub,
                        isSelected: state.mode == AttendanceMode.punchIn,
                        onTap: () => onModeChanged(AttendanceMode.punchIn),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: AttendanceModeCard(
                        icon: Icons.quiz_outlined,
                        title: StringsManager.modeQuiz,
                        subtitle: StringsManager.modeQuizSub,
                        isSelected: state.mode == AttendanceMode.quiz,
                        onTap: () => onModeChanged(AttendanceMode.quiz),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),
                _SectionLabel(StringsManager.sessionLocation),
                SizedBox(height: 10.h),
                SessionLocationCard(
                  radiusMeters: state.radiusMeters,
                  latitude: state.latitude,
                  longitude: state.longitude,
                  accuracy: state.accuracy,
                  isLocating: state.isLocating,
                  errorMessage: state.locationError,
                  onRetry: onRefreshLocation,
                ),
                SizedBox(height: 16.h),
                RadiusSelector(
                  selectedMeters: state.radiusMeters,
                  onChanged: onRadiusChanged,
                ),
                SizedBox(height: 14.h),
                MockLocationRow(
                  value: state.detectMock,
                  onChanged: onDetectMockChanged,
                ),
                SizedBox(height: 10.h),
                const SessionDurationRow(),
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
                onPressed: state.isStarting ? null : onStart,
                child: ButtonChild(
                  text: StringsManager.startAttendanceCaps,
                  loading: state.isStarting,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        fontSize: 13.sp,
        fontWeight: FontWeight.w600,
        color: ColorsManager.Ink,
      ),
    );
  }
}