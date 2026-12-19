/// سؤال الكويز زي ما الطالب بيشوفه: النص والاختيارات بس.
/// مفيش correctIndex هنا عن قصد، والإجابة الصح مش بتتبعت للموبايل خالص.
class QuizPublicQuestion {
  final int index;
  final String text;
  final List<String> options;

  const QuizPublicQuestion({
    required this.index,
    required this.text,
    required this.options,
  });

  factory QuizPublicQuestion.fromMap(Map<String, dynamic> map) {
    final rawOptions = (map['options'] as List?) ?? const [];
    return QuizPublicQuestion(
      index: (map['index'] as num?)?.toInt() ?? 0,
      text: (map['text'] as String?) ?? '',
      options: rawOptions.map((value) => '$value').toList(),
    );
  }
}

/// الكويز اللي الطالب بيحله: سشن واحدة، 5 أسئلة، بدون الإجابات.
class SessionQuizModel {
  final String sessionId;
  final List<QuizPublicQuestion> questions;

  const SessionQuizModel({required this.sessionId, required this.questions});

  factory SessionQuizModel.fromMap(String sessionId, Map<String, dynamic> map) {
    final raw = (map['questions'] as List?) ?? const [];
    return SessionQuizModel(
      sessionId: sessionId,
      questions: raw
          .whereType<Map<String, dynamic>>()
          .map(QuizPublicQuestion.fromMap)
          .toList()
        ..sort((a, b) => a.index.compareTo(b.index)),
    );
  }
}