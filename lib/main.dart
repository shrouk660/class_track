import 'package:class_track/ui/auth/forget_password/forget_password_screen.dart';
import 'package:class_track/ui/auth/login/screen/login_screen.dart';
import 'package:class_track/ui/auth/register/screen/register_screen.dart';
import 'package:class_track/ui/auth/view_model/auth_cubit.dart';
import 'package:class_track/ui/home/student/screen/home_student_screen.dart';
import 'package:class_track/ui/home/student/view_model/student_home_cubit.dart';
import 'package:class_track/ui/home/teacher/screen/home_teacher_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/resources/app_theme.dart';
import 'core/resources/routes_manager.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final prefs = await SharedPreferences.getInstance();
  final savedRole = prefs.getString('role');

  runApp(
    EasyLocalization(
      supportedLocales: const [
        Locale('en'),
        Locale('ar'),
      ],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: MyApp(savedRole: savedRole),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.savedRole});

  final String? savedRole;

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 800),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Class Track ',
          theme: AppTheme.theme,
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: context.locale,
          routes: {
            RoutesManager.logIn: (context) => BlocProvider(
              create: (_) => AuthCubit(),
              child: const LogInScreen(),
            ),
            RoutesManager.register: (context) => BlocProvider(
              create: (_) => AuthCubit(),
              child: const RegisterScreen(),
            ),
            RoutesManager.forgotPassword: (context) => BlocProvider(
              create: (_) => AuthCubit(),
              child: const ForgotPasswordScreen(),
            ),
            RoutesManager.studentHome: (context) => BlocProvider(
              create: (_) => StudentHomeCubit()..loadUser(),
              child: const HomeStudentScreen(),
            ),
            RoutesManager.teacherHome: (context) => const HomeTeacherScreen(),
          },
          initialRoute: FirebaseAuth.instance.currentUser == null
              ? RoutesManager.logIn
              : savedRole == 'teacher'
                  ? RoutesManager.teacherHome
                  : savedRole == 'student'
                      ? RoutesManager.studentHome
                      : RoutesManager.logIn,
        );
      },
    );
  }
}