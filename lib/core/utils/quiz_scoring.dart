
({int score, int total}) calculateQuizScore({
  required Map<int, int> keys,
  required Map<String, int> answers,
}) {
  var score = 0;
  answers.forEach((question, option) {
    final index = int.tryParse(question);
    if (index != null && keys[index] == option) score++;
  });
  return (score: score, total: keys.length);
}
