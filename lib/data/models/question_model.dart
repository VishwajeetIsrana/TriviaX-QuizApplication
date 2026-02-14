class QuestionModel {
  final String id;
  final String question;
  final String correctAnswer;
  final List<String> incorrectAnswers;
  final String difficulty;
  final String category;

  QuestionModel({
    required this.id,
    required this.question,
    required this.correctAnswer,
    required this.incorrectAnswers,
    required this.difficulty,
    required this.category,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      id: json['id'],
      question: json['question'],
      correctAnswer: json['correctAnswer'],
      incorrectAnswers: List<String>.from(json['incorrectAnswers']),
      difficulty: json['difficulty'],
      category: json['category'],
    );
  }

  List<String> get shuffledOptions {
    final options = [...incorrectAnswers, correctAnswer];
    options.shuffle();
    return options;
  }
}
