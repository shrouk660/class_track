import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Bottom sheet to switch between English and Arabic.
/// Language names are always written in their own language.
Future<void> showLanguageSheet(BuildContext context) {
  const languages = [('English', 'en'), ('العربية', 'ar')];

  return showModalBottomSheet<void>(
    context: context,
    builder: (sheetContext) {
      final current = context.locale.languageCode;
      return SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                StringsManager.chooseLanguage,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              SizedBox(height: 8.h),
              for (final (name, code) in languages)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(name),
                  trailing: code == current
                      ? const Icon(Icons.check_rounded,
                      color: ColorsManager.primaryColor)
                      : null,
                  onTap: () async {
                    await context.setLocale(Locale(code));
                    if (sheetContext.mounted) Navigator.pop(sheetContext);
                  },
                ),
            ],
          ),
        ),
      );
    },
  );
}
