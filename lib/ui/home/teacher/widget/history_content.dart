import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/model/session_history_model.dart';
import 'package:class_track/ui/home/teacher/tabs/history_tab/view_model/history_state.dart';
import 'package:class_track/ui/home/teacher/widget/attendance_rate_chart.dart';
import 'package:class_track/ui/home/teacher/widget/history_class_selector.dart';
import 'package:class_track/ui/home/teacher/widget/history_session_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HistoryContent extends StatelessWidget {
  const HistoryContent({
    super.key,
    required this.state,
    required this.onClassChanged,
    required this.onRefresh,
    required this.onOpenSession,
    required this.onExport,
  });
  final VoidCallback onExport;
  final HistoryReady state;
  final ValueChanged<int> onClassChanged;
  final Future<void> Function() onRefresh;
  final ValueChanged<SessionHistoryModel> onOpenSession;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  StringsManager.historyAndReports,
                  style: textTheme.headlineSmall?.copyWith(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w700,
                    color: ColorsManager.Ink,
                  ),
                ),
              ),
              IconButton(
                onPressed: state.hasClasses ? onExport : null,
                tooltip: StringsManager.exportReport,
                icon: Icon(
                  Icons.ios_share_rounded,
                  size: 22.r,
                  color: state.hasClasses
                      ? ColorsManager.Ink
                      : ColorsManager.Muted,
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          if (!state.hasClasses)
            _EmptyCard(
              icon: Icons.menu_book_outlined,
              title: StringsManager.noClassesYet,
              hint: StringsManager.noClassesHint,
            )
          else ...[
            HistoryClassSelector(
              classes: state.classes,
              selectedIndex: state.selectedIndex,
              onChanged: onClassChanged,
            ),
            SizedBox(height: 14.h),
            if (state.isLoadingSessions)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 40.h),
                child: const Center(child: CircularProgressIndicator()),
              )
            else if (!state.hasSessions)
              _EmptyCard(
                icon: Icons.insights_outlined,
                title: StringsManager.noHistorySessions,
                hint: StringsManager.noHistorySessionsHint,
              )
            else ...[
                AttendanceRateChart(
                  sessions: state.sessions,
                  averagePercent: state.averagePercent,
                ),
                SizedBox(height: 18.h),
                Text(
                  StringsManager.pastSessions,
                  style: textTheme.titleMedium?.copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: ColorsManager.Ink,
                  ),
                ),
                SizedBox(height: 10.h),
                for (final history in state.sessions) ...[
                  HistorySessionRow(
                    history: history,
                    onTap: () => onOpenSession(history),
                  ),
                  SizedBox(height: 10.h),
                ],
              ],
          ],
        ],
      ),
    );
  }
}
class _EmptyCard extends StatelessWidget {
  const _EmptyCard({
    required this.icon,
    required this.title,
    required this.hint,
  });

  final IconData icon;
  final String title;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 28.h),
      decoration: BoxDecoration(
        color: ColorsManager.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: ColorsManager.Line),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 26.r,
            backgroundColor: ColorsManager.infoChipBg,
            child: Icon(icon, size: 26.r, color: ColorsManager.primaryColor),
          ),
          SizedBox(height: 12.h),
          Text(
            title,
            textAlign: TextAlign.center,
            style: textTheme.titleMedium?.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: ColorsManager.Ink,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            hint,
            textAlign: TextAlign.center,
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