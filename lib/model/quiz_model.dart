import 'package:cloud_firestore/cloud_firestore.dart';

class QuizQuestionModel {
  final String text;
  final List<String> options;
  final int correctIndex;

  const QuizQuestionModel({
    required this.text,
    required this.options,
    required this.correctIndex,
  });

  static const int optionCount = 4;

  bool get hasAnswer => correctIndex >= 0 && correctIndex < optionCount;

  bool get isComplete =>
      text.trim().isNotEmpty &&
          hasAnswer &&
          options.length == optionCount &&
          options.every((option) => option.trim().isNotEmpty);

  factory QuizQuestionModel.empty() => QuizQuestionModel(
    text: '',
    options: List<String>.filled(optionCount, ''),
    correctIndex: -1,
  );

  QuizQuestionModel copyWith({
    String? text,
    List<String>? options,
    int? correctIndex,
  }) {
    return QuizQuestionModel(
      text: text ?? this.text,
      options: options ?? this.options,
      correctIndex: correctIndex ?? this.correctIndex,
    );
  }

  QuizQuestionModel withOption(int index, String value) {
    if (index < 0 || index >= optionCount) return this;
    final next = List<String>.from(options);
    next[index] = value;
    return copyWith(options: next);
  }

  Map<String, dynamic> toMap() => {
    'text': text.trim(),
    'options': options.map((option) => option.trim()).toList(),
    'correctIndex': correctIndex,
  };

  factory QuizQuestionModel.fromMap(Map<String, dynamic> map) {
    final rawOptions = (map['options'] as List?) ?? const [];
    final options = rawOptions.map((value) => '$value').toList();
    while (options.length < optionCount) {
      options.add('');
    }
    return QuizQuestionModel(
      text: (map['text'] as String?) ?? '',
      options: options.take(optionCount).toList(),
      correctIndex: (map['correctIndex'] as num?)?.toInt() ?? -1,
    );
  }
}

class QuizModel {
  final String classId;
  final String teacherId;
  final List<QuizQuestionModel> questions;
  final DateTime? updatedAt;

  const QuizModel({
    required this.classId,
    required this.teacherId,
    required this.questions,
    this.updatedAt,
  });

  static const int questionCount = 5;

  bool get isComplete =>
      questions.length == questionCount &&
          questions.every((question) => question.isComplete);

  factory QuizModel.empty(String classId) => QuizModel(
    classId: classId,
    teacherId: '',
    questions: List<QuizQuestionModel>.generate(
      questionCount,
          (_) => QuizQuestionModel.empty(),
    ),
  );

  factory QuizModel.fromMap(String classId, Map<String, dynamic> map) {
    final raw = (map['questions'] as List?) ?? const [];
    final questions = raw
        .whereType<Map>()
        .map((item) => QuizQuestionModel.fromMap(Map<String, dynamic>.from(item)))
        .toList();
    while (questions.length < questionCount) {
      questions.add(QuizQuestionModel.empty());
    }
    final updated = map['updatedAt'];
    return QuizModel(
      classId: classId,
      teacherId: (map['teacherId'] as String?) ?? '',
      questions: questions.take(questionCount).toList(),
      updatedAt: updated is Timestamp ? updated.toDate() : null,
    );
  }
}