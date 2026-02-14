import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:triviax/features/quiz/quiz_controller.dart';
import 'package:triviax/features/quiz/state/quiz_state.dart';
import '../data/services/trivia_api_service.dart';
import '../data/repository/quiz_repository.dart';
import '../data/models/question_model.dart';

final apiServiceProvider = Provider((ref) => TriviaApiService());

final quizRepositoryProvider = Provider(
  (ref) => QuizRepository(ref.read(apiServiceProvider)),
);

final quizQuestionsProvider =
    FutureProvider.family<List<QuestionModel>, String>((ref, difficulty) async {
  final repo = ref.read(quizRepositoryProvider);
  return repo.getQuestions(difficulty);
});
final quizControllerProvider =
    StateNotifierProvider<QuizController, QuizState>(
  (ref) => QuizController(),
);
