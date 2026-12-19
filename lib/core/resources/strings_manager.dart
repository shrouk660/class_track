import 'package:easy_localization/easy_localization.dart';

/// All UI texts. Keys match assets/translations/en.json and ar.json.
abstract final class StringsManager {

  // General
  static String get appName => 'appName'.tr();
  static String get retry => 'retry'.tr();
  static String get cancel => 'cancel'.tr();
  static String get confirm => 'confirm'.tr();
  static String get save => 'save'.tr();
  static String get done => 'done'.tr();
  static String get close => 'close'.tr();
  static String get copy => 'copy'.tr();
  static String get share => 'share'.tr();
  static String get copied => 'copied'.tr();
  static String get next => 'next'.tr();
  static String get back => 'back'.tr();
  static String get finish => 'finish'.tr();
  static String get or => 'or'.tr();
  static String get all => 'all'.tr();
  static String get today => 'today'.tr();
  static String get yesterday => 'yesterday'.tr();
  static String get student => 'student'.tr();
  static String get teacher => 'teacher'.tr();
  static String get students => 'students'.tr();
  static String get sessions => 'sessions'.tr();
  static String get tabHome => 'tabHome'.tr();
  static String get tabHistory => 'tabHistory'.tr();
  static String get tabProfile => 'tabProfile'.tr();

  // Authentication
  static String get login => 'login'.tr();
  static String get welcomeBack => 'welcomeBack'.tr();
  static String get loginSubtitle => 'loginSubtitle'.tr();
  static String get universityEmail => 'universityEmail'.tr();
  static String get email => 'email'.tr();
  static String get password => 'password'.tr();
  static String get confirmPassword => 'confirmPassword'.tr();
  static String get passwordHint => 'passwordHint'.tr();
  static String get confirmPasswordHint => 'confirmPasswordHint'.tr();
  static String get forgotPassword => 'forgotPassword'.tr();
  static String get resetPassword => 'resetPassword'.tr();
  static String get resetEmailSent => 'resetEmailSent'.tr();
  static String get dontHaveAccount => 'dontHaveAccount'.tr();
  static String get alreadyHaveAccount => 'alreadyHaveAccount'.tr();
  static String get register => 'register'.tr();
  static String get createAccount => 'createAccount'.tr();
  static String get studentRegistration => 'studentRegistration'.tr();
  static String get teacherRegistration => 'teacherRegistration'.tr();
  static String get studentRegistrationSubtitle => 'studentRegistrationSubtitle'.tr();
  static String get teacherRegistrationSubtitle => 'teacherRegistrationSubtitle'.tr();
  static String get fullName => 'fullName'.tr();
  static String get studentId => 'studentId'.tr();
  static String get studentIdHint => 'studentIdHint'.tr();

  // Errors & validation
  static String get errorRequired => 'errorRequired'.tr();
  static String get errorInvalidEmail => 'errorInvalidEmail'.tr();
  static String get errorPasswordInvalid => 'errorPasswordInvalid'.tr();
  static String get errorPasswordsNotMatch => 'errorPasswordsNotMatch'.tr();
  static String get errorInvalidCredential => 'errorInvalidCredential'.tr();
  static String get errorEmailInUse => 'errorEmailInUse'.tr();
  static String get errorWeakPassword => 'errorWeakPassword'.tr();
  static String get errorNetwork => 'errorNetwork'.tr();
  static String get errorTooManyRequests => 'errorTooManyRequests'.tr();
  static String get errorUserDisabled => 'errorUserDisabled'.tr();
  static String get errorUnknown => 'errorUnknown'.tr();
  static String errorRoleMismatch(Object role) => 'errorRoleMismatch'.tr(args: ['$role']);
  static String get errorStudentIdInUse => 'errorStudentIdInUse'.tr();

  // Teacher home & classes
  static String get goodMorning => 'goodMorning'.tr();
  static String get readyForClass => 'readyForClass'.tr();
  static String get startAttendanceSession => 'startAttendanceSession'.tr();
  static String get startAttendanceHint => 'startAttendanceHint'.tr();
  static String get startAttendance => 'startAttendance'.tr();
  static String get myClasses => 'myClasses'.tr();
  static String get newClass => 'newClass'.tr();
  static String get joinCode => 'joinCode'.tr();
  static String studentsCount(Object count) => 'studentsCount'.tr(args: ['$count']);
  static String get noClassesYet => 'noClassesYet'.tr();
  static String get noClassesHint => 'noClassesHint'.tr();

  // Create class
  static String get createClass => 'createClass'.tr();
  static String get className => 'className'.tr();
  static String get semester => 'semester'.tr();
  static String get joinCodeAuto => 'joinCodeAuto'.tr();
  static String get joinCodeHint => 'joinCodeHint'.tr();
  static String get registerStudentsManually => 'registerStudentsManually'.tr();
  static String get addStudent => 'addStudent'.tr();
  static String get errorStudentNotFound => 'errorStudentNotFound'.tr();

  // Class details
  static String get classDetails => 'classDetails'.tr();
  static String get avgAttendance => 'avgAttendance'.tr();
  static String get startAttendanceSessionBtn => 'startAttendanceSessionBtn'.tr();
  static String idValue(Object id) => 'idValue'.tr(args: ['$id']);

  // Start session
  static String get classLabel => 'classLabel'.tr();
  static String get attendanceMode => 'attendanceMode'.tr();
  static String get modePunchIn => 'modePunchIn'.tr();
  static String get modePunchInSub => 'modePunchInSub'.tr();
  static String get modeQuiz => 'modeQuiz'.tr();
  static String get modeQuizSub => 'modeQuizSub'.tr();
  static String get sessionLocation => 'sessionLocation'.tr();
  static String locationCaptured(Object accuracy) => 'locationCaptured'.tr(args: ['$accuracy']);
  static String get allowedRadius => 'allowedRadius'.tr();
  static String metersValue(Object meters) => 'metersValue'.tr(args: ['$meters']);
  static String get sessionDuration => 'sessionDuration'.tr();
  static String get durationFixed => 'durationFixed'.tr();
  static String get startAttendanceCaps => 'startAttendanceCaps'.tr();
  static String get errorLocationUnavailable => 'errorLocationUnavailable'.tr();
  static String get errorQuizNeedsQuestions => 'errorQuizNeedsQuestions'.tr();

  // Live monitor & results
  static String get liveSession => 'liveSession'.tr();
  static String get statusActive => 'statusActive'.tr();
  static String get statusClosed => 'statusClosed'.tr();
  static String get present => 'present'.tr();
  static String get rejected => 'rejected'.tr();
  static String get absent => 'absent'.tr();
  static String get waiting => 'waiting'.tr();
  static String get remaining => 'remaining'.tr();
  static String expiresAt(Object time) => 'expiresAt'.tr(args: ['$time']);
  static String get liveAttendance => 'liveAttendance'.tr();
  static String get endSessionNow => 'endSessionNow'.tr();
  static String get endSessionTitle => 'endSessionTitle'.tr();
  static String get endSessionBody => 'endSessionBody'.tr();
  static String get sessionResults => 'sessionResults'.tr();
  static String get studentColumn => 'studentColumn'.tr();
  static String get distanceColumn => 'distanceColumn'.tr();
  static String get scoreColumn => 'scoreColumn'.tr();
  static String get statusColumn => 'statusColumn'.tr();
  static String get exportCsv => 'exportCsv'.tr();
  static String get exportPdf => 'exportPdf'.tr();
  static String get noResults => 'noResults'.tr();

  // Quiz builder (teacher)
  static String get quizQuestions => 'quizQuestions'.tr();
  static String questionOf(Object current, Object total) => 'questionOf'.tr(args: ['$current', '$total']);
  static String get questionText => 'questionText'.tr();
  static String get optionsHint => 'optionsHint'.tr();
  static String get correct => 'correct'.tr();
  static String get previous => 'previous'.tr();
  static String get nextQuestion => 'nextQuestion'.tr();
  static String get saveQuiz => 'saveQuiz'.tr();
  static String get errorQuizIncomplete => 'errorQuizIncomplete'.tr();
  static String get quizSaved => 'quizSaved'.tr();

  // History & reports
  static String get historyAndReports => 'historyAndReports'.tr();
  static String get attendanceRatePerSession => 'attendanceRatePerSession'.tr();
  static String averagePercent(Object percent) => 'averagePercent'.tr(args: ['$percent']);
  static String get pastSessions => 'pastSessions'.tr();
  static String get myAttendance => 'myAttendance'.tr();
  static String get overallAttendance => 'overallAttendance'.tr();
  static String sessionsAttended(Object attended, Object total) => 'sessionsAttended'.tr(args: ['$attended', '$total']);
  static String rejectedCount(Object count) => 'rejectedCount'.tr(args: ['$count']);

  // Profile
  static String get profile => 'profile'.tr();
  static String get editProfile => 'editProfile'.tr();
  static String get notifications => 'notifications'.tr();
  static String get defaultSessionRadius => 'defaultSessionRadius'.tr();
  static String get language => 'language'.tr();
  static String get currentLanguage => 'currentLanguage'.tr();
  static String get logout => 'logout'.tr();
  static String get logoutConfirm => 'logoutConfirm'.tr();
  static String get classesStat => 'classesStat'.tr();
  static String get locationPermission => 'locationPermission'.tr();
  static String get joinAnotherClass => 'joinAnotherClass'.tr();

  // Student home & join class
  static String hiName(Object name) => 'hiName'.tr(args: ['$name']);
  static String studentIdValue(Object id) => 'studentIdValue'.tr(args: ['$id']);
  static String get sessionActiveBanner => 'sessionActiveBanner'.tr();
  static String sessionBannerBody(Object teacherName) => 'sessionBannerBody'.tr(args: ['$teacherName']);
  static String get openSession => 'openSession'.tr();
  static String get attendedLabel => 'attendedLabel'.tr();
  static String get joinClassWithCode => 'joinClassWithCode'.tr();
  static String get joinClass => 'joinClass'.tr();
  static String get enterClassCode => 'enterClassCode'.tr();
  static String get askTeacherCode => 'askTeacherCode'.tr();
  static String get classJoinCode => 'classJoinCode'.tr();
  static String teacherAndSemester(Object teacherName, Object semester) => 'teacherAndSemester'.tr(args: ['$teacherName', '$semester']);
  static String get errorInvalidClassCode => 'errorInvalidClassCode'.tr();
  static String get errorAlreadyEnrolled => 'errorAlreadyEnrolled'.tr();
  static String get joinedSuccessfully => 'joinedSuccessfully'.tr();

  // Location permission
  static String get allowLocationAccess => 'allowLocationAccess'.tr();
  static String get locationExplain => 'locationExplain'.tr();
  static String get locationPoint1 => 'locationPoint1'.tr();
  static String get locationPoint2 => 'locationPoint2'.tr();
  static String get locationPoint3 => 'locationPoint3'.tr();
  static String get allowWhileUsing => 'allowWhileUsing'.tr();
  static String get notNow => 'notNow'.tr();
  static String get openSettings => 'openSettings'.tr();
  static String get errorLocationDenied => 'errorLocationDenied'.tr();
  static String get closesAt => 'closesAt'.tr();
  static String get checkedIn => 'checkedIn'.tr();
  static String get noLiveRecords => 'noLiveRecords'.tr();
  static String get liveRecordsHint => 'liveRecordsHint'.tr();
  static String get sessionClosedNote => 'sessionClosedNote'.tr();
  static String get backToClass => 'backToClass'.tr();

  // Active session & attendance result
  static String get attendanceTitle => 'attendanceTitle'.tr();
  static String get sessionActiveBadge => 'sessionActiveBadge'.tr();
  static String get validFor => 'validFor'.tr();
  static String get checkLocationToPunch => 'checkLocationToPunch'.tr();
  static String get locationReady => 'locationReady'.tr();
  static String gpsAccuracy(Object accuracy) => 'gpsAccuracy'.tr(args: ['$accuracy']);
  static String get gettingLocation => 'gettingLocation'.tr();
  static String get punchIn => 'punchIn'.tr();
  static String get serverVerifiedNote => 'serverVerifiedNote'.tr();
  static String get startQuiz => 'startQuiz'.tr();
  static String get attendanceRecorded => 'attendanceRecorded'.tr();
  static String get markedPresent => 'markedPresent'.tr();
  static String distanceAllowedValue(Object distance, Object allowed) => 'distanceAllowedValue'.tr(args: ['$distance', '$allowed']);
  static String get distanceLabel => 'distanceLabel'.tr();
  static String get timeLabel => 'timeLabel'.tr();
  static String get sessionLabel => 'sessionLabel'.tr();
  static String get statusLabel => 'statusLabel'.tr();
  static String get outsideArea => 'outsideArea'.tr();
  static String get outsideAreaHint => 'outsideAreaHint'.tr();
  static String get yourDistance => 'yourDistance'.tr();
  static String get checkLocationAgain => 'checkLocationAgain'.tr();
  static String get backToHome => 'backToHome'.tr();
  static String get sessionExpired => 'sessionExpired'.tr();
  static String get sessionExpiredHint => 'sessionExpiredHint'.tr();
  static String get rejectedWhen => 'rejectedWhen'.tr();
  static String get reasonExpired => 'reasonExpired'.tr();
  static String get reasonNotEnrolled => 'reasonNotEnrolled'.tr();
  static String get reasonNoGps => 'reasonNoGps'.tr();
  static String get reasonOutside => 'reasonOutside'.tr();
  static String get reasonDuplicate => 'reasonDuplicate'.tr();

  // Quiz (student)
  static String get attendanceQuiz => 'attendanceQuiz'.tr();
  static String locationVerifiedDistance(Object distance) => 'locationVerifiedDistance'.tr(args: ['$distance']);
  static String get reviewAnswers => 'reviewAnswers'.tr();
  static String get timeLeft => 'timeLeft'.tr();
  static String get allAnswered => 'allAnswered'.tr();
  static String get answersLocked => 'answersLocked'.tr();
  static String get submitQuiz => 'submitQuiz'.tr();
  static String get backToQuestions => 'backToQuestions'.tr();
  static String get quizSubmitted => 'quizSubmitted'.tr();
  static String get yourScore => 'yourScore'.tr();
  static String scoreOutOf(Object score, Object total) => 'scoreOutOf'.tr(args: ['$score', '$total']);
  static String get locationLabel => 'locationLabel'.tr();
  static String verifiedDistance(Object distance) => 'verifiedDistance'.tr(args: ['$distance']);
  static String get submittedAt => 'submittedAt'.tr();
  static String get attendanceLabel => 'attendanceLabel'.tr();
  static String get exitQuizTitle => 'exitQuizTitle'.tr();
  static String get exitQuizBody => 'exitQuizBody'.tr();
  static String get errorAnswerAll => 'errorAnswerAll'.tr();

  // Bonus: notifications, QR, mock location, export
  static String get pushNotifications => 'pushNotifications'.tr();
  static String get pushNotificationsSub => 'pushNotificationsSub'.tr();
  static String get notifSessionStarted => 'notifSessionStarted'.tr();
  static String notifSessionStartedBody(Object className) => 'notifSessionStartedBody'.tr(args: ['$className']);
  static String get notifMarkedPresent => 'notifMarkedPresent'.tr();
  static String get notifRejected => 'notifRejected'.tr();
  static String get modeQr => 'modeQr'.tr();
  static String get modeQrSub => 'modeQrSub'.tr();
  static String get qrAttendance => 'qrAttendance'.tr();
  static String get qrScanHint => 'qrScanHint'.tr();
  static String qrRefreshIn(Object time) => 'qrRefreshIn'.tr(args: ['$time']);
  static String get scanQrTitle => 'scanQrTitle'.tr();
  static String get scanQrHint => 'scanQrHint'.tr();
  static String get mockDetected => 'mockDetected'.tr();
  static String get mockDetectedBody => 'mockDetectedBody'.tr();
  static String get toFixIt => 'toFixIt'.tr();
  static String get mockFix1 => 'mockFix1'.tr();
  static String get mockFix2 => 'mockFix2'.tr();
  static String get mockFix3 => 'mockFix3'.tr();
  static String get tryAgain => 'tryAgain'.tr();
  static String get detectMockLocation => 'detectMockLocation'.tr();
  static String get detectMockLocationSub => 'detectMockLocationSub'.tr();
  static String get mockFlagNote => 'mockFlagNote'.tr();
  static String get flagged => 'flagged'.tr();
  static String get exportReport => 'exportReport'.tr();
  static String get exportRange => 'exportRange'.tr();
  static String get rangeLastSession => 'rangeLastSession'.tr();
  static String get rangeThisMonth => 'rangeThisMonth'.tr();
  static String get includeColumns => 'includeColumns'.tr();
  static String get colStudentNameId => 'colStudentNameId'.tr();
  static String get colDistance => 'colDistance'.tr();
  static String get colQuizScore => 'colQuizScore'.tr();
  static String get colMockFlag => 'colMockFlag'.tr();
  static String get universityOrStaffId => 'universityOrStaffId'.tr();
  static String get activateAccount => 'activateAccount'.tr();
  static String get activateYourAccount => 'activateYourAccount'.tr();
  static String get activateSubtitle => 'activateSubtitle'.tr();
  static String get errorInvalidId => 'errorInvalidId'.tr();
  static String get resetPasswordSubtitle => 'resetPasswordSubtitle'.tr();
  static String get sendResetLink => 'sendResetLink'.tr();
  static String get errorIdNotFound => 'errorIdNotFound'.tr();
  static String get errorIdNotRegistered => 'errorIdNotRegistered'.tr();
  static String get errorIdAlreadyActivated => 'errorIdAlreadyActivated'.tr();
  static String get errorIdNotActivated => 'errorIdNotActivated'.tr();
  static String get errorGeneric => 'errorGeneric'.tr();
  static String get permissionAllowed => 'permissionAllowed'.tr();
  static String get permissionDenied => 'permissionDenied'.tr();
  static String get chooseLanguage => 'chooseLanguage'.tr();
  static String get questionLabel => 'questionLabel'.tr();
  static String get optionLabel => 'optionLabel'.tr();
  static String get ofTotal => 'ofTotal'.tr();
  static String get quizReady => 'quizReady'.tr();
  static String get errorQuizMissing => 'errorQuizMissing'.tr();
  // Session results
  static String get allFilter => 'allFilter'.tr();
  static String get noSessionRecords => 'noSessionRecords'.tr();
  static String get noSessionRecordsHint => 'noSessionRecordsHint'.tr();

  static String resultRejectedNote(String name, String meters) =>
      'resultRejectedNote'.tr(args: [name, meters]);

  static String resultRejectedNoteScore(
      String name,
      String score,
      String meters,
      ) =>
      'resultRejectedNoteScore'.tr(args: [name, score, meters]);
  static String get noHistorySessions => 'noHistorySessions'.tr();
  static String get noHistorySessionsHint => 'noHistorySessionsHint'.tr();
  static String get attendanceRateBasis => 'attendanceRateBasis'.tr();
  static String get colDate => 'colDate'.tr();
  static String get exportCsvSub => 'exportCsvSub'.tr();
  static String get exportPdfSub => 'exportPdfSub'.tr();
  static String get exportNoSessions => 'exportNoSessions'.tr();
  static String get exportPdfNeedsFont => 'exportPdfNeedsFont'.tr();
  static String get mockFlagYes => 'mockFlagYes'.tr();
  static String get studentIdColumn => 'studentIdColumn'.tr();
  static String get scanQuizSheet => 'scanQuizSheet'.tr();
  static String get ocrReading => 'ocrReading'.tr();
  static String get ocrNoQuestions => 'ocrNoQuestions'.tr();
  static String get ocrFailed => 'ocrFailed'.tr();
  static String get ocrReviewNote => 'ocrReviewNote'.tr();
  static String get scorePending => 'scorePending'.tr();
  static String get errorLocationTimeout => 'errorLocationTimeout'.tr();
  static String reasonLowAccuracy(Object accuracy) =>
      'reasonLowAccuracy'.tr(args: ['$accuracy']);
  static String get weakSignal => 'weakSignal'.tr();
  static String get noOpenSession => 'noOpenSession'.tr();
}