class JoinCodeModel {
  final String code;
  final String classId;
  final String className;
  final String semester;
  final String teacherId;
  final String teacherName;

  const JoinCodeModel({
    required this.code,
    required this.classId,
    required this.className,
    required this.semester,
    required this.teacherId,
    required this.teacherName,
  });

  factory JoinCodeModel.fromMap(String code, Map<String, dynamic> map) {
    return JoinCodeModel(
      code: code,
      classId: (map['classId'] as String?) ?? '',
      className: (map['className'] as String?) ?? '',
      semester: (map['semester'] as String?) ?? '',
      teacherId: (map['teacherId'] as String?) ?? '',
      teacherName: (map['teacherName'] as String?) ?? '',
    );
  }
}