import '../../../data/models/question_model.dart';

class QuizState {
  final List<QuestionModel> questions;
  final int currentIndex;
  final int score;
  final int lives;
  final bool isQuizFinished;
  final String? selectedAnswer;
  final int timeLeft;
  final List<String> currentOptions;

  QuizState({
    this.questions = const [],
    this.currentIndex = 0,
    this.score = 0,
    this.lives = 3,
    this.isQuizFinished = false,
    this.selectedAnswer,
    this.timeLeft = 15,
    this.currentOptions = const [],
  });

  QuestionModel? get currentQuestion =>
      questions.isNotEmpty ? questions[currentIndex] : null;

  QuizState copyWith({
    List<QuestionModel>? questions,
    int? currentIndex,
    int? score,
    int? lives,
    bool? isQuizFinished,
    String? selectedAnswer,
    bool clearSelection = false,
    int? timeLeft,
    List<String>? currentOptions,
  }) {
    return QuizState(
      questions: questions ?? this.questions,
      currentIndex: currentIndex ?? this.currentIndex,
      score: score ?? this.score,
      lives: lives ?? this.lives,
      isQuizFinished: isQuizFinished ?? this.isQuizFinished,
      selectedAnswer: clearSelection ? null : (selectedAnswer ?? this.selectedAnswer),
      timeLeft: timeLeft ?? this.timeLeft,
      currentOptions: currentOptions ?? this.currentOptions,
    );
  }
}
