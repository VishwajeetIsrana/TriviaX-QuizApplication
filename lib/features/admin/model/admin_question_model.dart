import '../../../data/models/question_model.dart';

class AdminQuestionModel {
  final String question;
  final List<String> options;
  final String correctAnswer;

  AdminQuestionModel({
    required this.question,
    required this.options,
    required this.correctAnswer,
  });

  /// Convert to quiz question format
  QuestionModel toQuestionModel() {
    final incorrect =
        options.where((o) => o != correctAnswer).toList();

    return QuestionModel(
      id: DateTime.now().toString(),
      question: question,
      correctAnswer: correctAnswer,
      incorrectAnswers: incorrect,
      difficulty: "custom",
      category: "custom",
    );
  }
}
