
import 'package:triviax/features/admin/model/admin_question_model.dart';

class AdminState {
  final List<AdminQuestionModel> questions;

  AdminState({this.questions = const []});

  AdminState copyWith({
    List<AdminQuestionModel>? questions,
  }) {
    return AdminState(
      questions: questions ?? this.questions,
    );
  }
}
