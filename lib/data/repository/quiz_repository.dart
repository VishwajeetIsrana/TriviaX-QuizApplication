import '../models/question_model.dart';
import '../services/trivia_api_service.dart';

class QuizRepository {
  final TriviaApiService apiService;

  QuizRepository(this.apiService);

  Future<List<QuestionModel>> getQuestions(String difficulty) {
    return apiService.fetchQuestions(difficulty);
  }
}
