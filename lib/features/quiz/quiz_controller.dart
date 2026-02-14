import 'dart:async';
import 'package:flutter_riverpod/legacy.dart';
import '../../../data/models/question_model.dart';
import 'state/quiz_state.dart';
class QuizController extends StateNotifier<QuizState> {
  QuizController() : super(QuizState());

  Timer? _timer;
  static const int _timePerQuestion = 15;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void setQuestions(List<QuestionModel> questions) {
    state = state.copyWith(
      questions: questions,
      currentIndex: 0,
      score: 0,
      lives: 3,
      isQuizFinished: false,
      clearSelection: true,
      timeLeft: _timePerQuestion,
      currentOptions: questions.isNotEmpty ? questions[0].shuffledOptions : [],
    );
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    state = state.copyWith(timeLeft: _timePerQuestion);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.timeLeft > 0) {
        state = state.copyWith(timeLeft: state.timeLeft - 1);
      } else {
        _handleTimeout();
      }
    });
  }

  void _handleTimeout() {
    _timer?.cancel();
    if (state.selectedAnswer == null) {
      final newLives = state.lives - 1;
      state = state.copyWith(
        lives: newLives,
        selectedAnswer: '', 
      );
      if (newLives <= 0) finishQuiz();
    }
  }

  void selectAnswer(String answer) {
    if (state.selectedAnswer != null) return; // Already answered or timeout

    _timer?.cancel();

    final currentQuestion = state.currentQuestion!;
    bool isCorrect = answer == currentQuestion.correctAnswer;

    state = state.copyWith(
      selectedAnswer: answer,
      score: isCorrect ? state.score + 1 : state.score,
    );
  }

  void nextQuestion() {
    if (state.currentIndex + 1 >= state.questions.length) {
      finishQuiz();
    } else {
      final nextQuestion = state.questions[state.currentIndex + 1];
      state = state.copyWith(
        currentIndex: state.currentIndex + 1,
        clearSelection: true,
        currentOptions: nextQuestion.shuffledOptions,
      );
      _startTimer();
    }
  }

  void finishQuiz() {
    _timer?.cancel();
    state = state.copyWith(isQuizFinished: true);
  }

  void resetQuiz() {
    _timer?.cancel();
    state = QuizState();
  }
}
