import 'package:flutter_riverpod/legacy.dart';
import 'package:triviax/data/models/question_model.dart';
import '../state/admin_state.dart';
import '../model/admin_question_model.dart';

class AdminController extends StateNotifier<AdminState> {
  AdminController() : super(AdminState());

  /// Add question
  void addQuestion(AdminQuestionModel question) {
    state = state.copyWith(
      questions: [...state.questions, question],
    );
  }

  /// Edit question
  void editQuestion(int index, AdminQuestionModel question) {
    final updated = [...state.questions];
    updated[index] = question;
    state = state.copyWith(questions: updated);
  }

  /// Delete question
  void deleteQuestion(int index) {
    final updated = [...state.questions]..removeAt(index);
    state = state.copyWith(questions: updated);
  }

  /// Clear all
  void clearAll() {
    state = AdminState();
  }

  List<QuestionModel> getQuizQuestions() {
  return state.questions
      .map((q) => q.toQuestionModel())
      .toList();
}
}
