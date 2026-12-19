import 'package:class_track/data/repositories/firebase_attendance_repository.dart';
import 'package:class_track/data/repositories/firebase_auth_repository.dart';
import 'package:class_track/data/repositories/firebase_class_repository.dart';
import 'package:class_track/data/repositories/firebase_quiz_repository.dart';
import 'package:class_track/data/repositories/firebase_session_repository.dart';
import 'package:class_track/data/repositories/repository_scope.dart';
import 'package:class_track/model/class_model.dart';
import 'package:class_track/ui/auth/forget_password/forget_password_screen.dart';
import 'package:class_track/ui/auth/login/screen/login_screen.dart';
import 'package:class_track/ui/auth/register/screen/register_screen.dart';
import 'package:class_track/ui/auth/view_model/auth_cubit.dart';
import 'package:class_track/ui/class_details/screen/class_details_screen.dart';
import 'package:class_track/ui/class_details/view_model/class_details_cubit.dart';
import 'package:class_track/ui/create_class/screen/creat_class_screen.dart';
import 'package:class_track/ui/create_class/view_model/create_class_cubit.dart';
import 'package:class_track/ui/home/student/screen/home_student_screen.dart';
import 'package:class_track/ui/home/student/view_model/student_home_cubit.dart';
import 'package:class_track/ui/home/teacher/screen/home_teacher_screen.dart';
import 'package:class_track/ui/home/teacher/tabs/home_tab/view_model/teacher_home_cubit.dart';
import 'package:class_track/ui/join_class/screen/join_class_screen.dart';
import 'package:class_track/ui/join_class/view_model/join_class_cubit.dart';
import 'package:class_track/ui/live_session/screen/live_session_screen.dart';
import 'package:class_track/ui/live_session/view_model/live_session_cubit.dart';
import 'package:class_track/ui/quiz_builder/screen/quiz_builder_screen.dart';
import 'package:class_track/ui/quiz_builder/view_model/quiz_builder_cubit.dart';
import 'package:class_track/ui/session_results/screen/session_results_screen.dart';
import 'package:class_track/ui/session_results/view_model/session_results_cubit.dart';
import 'package:class_track/ui/start_session/screen/start_session_screen.dart';
import 'package:class_track/ui/start_session/view_model/start_session_cubit.dart';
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
    final authRepository = FirebaseAuthRepository();
    final classRepository = FirebaseClassRepository();
    final sessionRepository = FirebaseSessionRepository();
    final quizRepository = FirebaseQuizRepository();
    final attendanceRepository = FirebaseAttendanceRepository();

    return ScreenUtilInit(
      designSize: const Size(390, 800),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return RepositoryScope(
          auth: authRepository,
          classes: classRepository,
          sessions: sessionRepository,
          attendance: attendanceRepository,
          quizzes: quizRepository,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Class Track ',
            theme: AppTheme.theme,
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            routes: {
              RoutesManager.logIn: (context) => BlocProvider(
                create: (_) => AuthCubit(authRepository),
                child: const LogInScreen(),
              ),
              RoutesManager.register: (context) => BlocProvider(
                create: (_) => AuthCubit(authRepository),
                child: const RegisterScreen(),
              ),
              RoutesManager.forgotPassword: (context) => BlocProvider(
                create: (_) => AuthCubit(authRepository),
                child: const ForgotPasswordScreen(),
              ),
              RoutesManager.studentHome: (context) => BlocProvider(
                create: (_) => StudentHomeCubit(
                  authRepository,
                  classRepository,
                  sessionRepository,
                )..loadUser(),
                child: const HomeStudentScreen(),
              ),
              RoutesManager.teacherHome: (context) => BlocProvider(
                create: (_) => TeacherHomeCubit(
                  authRepository,
                  classRepository,
                )..loadHome(),
                child: const HomeTeacherScreen(),
              ),
              RoutesManager.createClass: (context) => BlocProvider(
                create: (_) => CreateClassCubit(classRepository),
                child: const CreateClassScreen(),
              ),
              RoutesManager.classDetails: (context) {
                final classModel = ModalRoute.of(context)!.settings.arguments
                as ClassModel;
                return BlocProvider(
                  create: (_) => ClassDetailsCubit(
                    classModel.id,
                    classRepository,
                    sessionRepository,
                  )..load(),
                  child: const ClassDetailsScreen(),
                );
              },
              RoutesManager.startSession: (context) {
                final classModel = ModalRoute.of(context)!.settings.arguments
                as ClassModel;
                return BlocProvider(
                  create: (_) => StartSessionCubit(
                    classModel,
                    sessionRepository,
                  )..init(),
                  child: const StartSessionScreen(),
                );
              },
              RoutesManager.liveSession: (context) {
                final args = ModalRoute.of(context)!.settings.arguments
                as LiveSessionArgs;
                return BlocProvider(
                  create: (_) => LiveSessionCubit(
                    args,
                    attendanceRepository,
                    quizRepository,
                  )..start(),
                  child: const LiveSessionScreen(),
                );
              },
              RoutesManager.quizBuilder: (context) {
                final classId =
                ModalRoute.of(context)!.settings.arguments as String;
                return BlocProvider(
                  create: (_) => QuizBuilderCubit(
                    classId,
                    quizRepository,
                  )..load(),
                  child: const QuizBuilderScreen(),
                );
              },
              RoutesManager.sessionResults: (context) {
                final args = ModalRoute.of(context)!.settings.arguments
                as SessionResultsArgs;
                return BlocProvider(
                  create: (_) => SessionResultsCubit(
                    args,
                    attendanceRepository,
                    classRepository,
                  )..load(),
                  child: const SessionResultsScreen(),
                );
              },
              RoutesManager.joinClass: (context) => BlocProvider(
                create: (_) => JoinClassCubit(classRepository),
                child: const JoinClassScreen(),
              ),


            },
            initialRoute: FirebaseAuth.instance.currentUser == null
                ? RoutesManager.logIn
                : savedRole == 'teacher'
                    ? RoutesManager.teacherHome
                    : savedRole == 'student'
                        ? RoutesManager.studentHome
                        : RoutesManager.logIn,
          ),
        );
      },
    );
  }
}