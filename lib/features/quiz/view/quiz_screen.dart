import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:confetti/confetti.dart';
import '../../../providers/quiz_provider.dart';
import '../state/quiz_state.dart';

class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({super.key});

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 1),
    );
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.deepPurple.shade900;

    final quizState = ref.watch(quizControllerProvider);
    final quizController = ref.read(quizControllerProvider.notifier);

    _listenToQuizState(context, ref);

    final question = quizState.currentQuestion;

    if (question == null) {
      return const Scaffold(body: Center(child: Text("No Questions Loaded")));
    }

    // Use cached options to prevent reshuffling on timer tick
    final options = quizState.currentOptions;

    // Modern Gradient Background
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Container(
        child: Stack(
          children: [
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header with Glassmorphism chips
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildGlassChip(
                          Icons.star_rounded,
                          "${quizState.score}",
                          Colors.amber,
                        ),
                        Text(
                          "TriviaX",
                          style: TextStyle(
                            color: textColor,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                          ),
                        ),
                        _buildGlassChip(
                          Icons.favorite_rounded,
                          "${quizState.lives}",
                          Colors.redAccent,
                        ),
                      ],
                    ),
                  ),

                  // Progress Bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        minHeight: 8,
                        value: quizState.timeLeft / 15.0,
                        backgroundColor: isDark
                            ? Colors.white24
                            : Colors.black12,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          quizState.timeLeft < 5
                              ? Colors.redAccent
                              : Colors.lightBlueAccent,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Question Counter
                  Center(
                    child: Text(
                      "Question ${quizState.currentIndex + 1} / ${quizState.questions.length}",
                      style: TextStyle(
                        color: isDark
                            ? Colors.white70
                            : Colors.deepPurple.shade700,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Question Card
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Text(
                        question.question,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                          height: 1.3,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Options
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      children: options.map((option) {
                        return _optionTile(
                          option,
                          quizState,
                          question.correctAnswer,
                          quizController,
                        );
                      }).toList(),
                    ),
                  ),

                  // Next Button
                  if (quizState.selectedAnswer != null)
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.deepPurple,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          elevation: 8,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () {
                          quizController.nextQuestion();
                        },
                        child: const Text(
                          "Next Question",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                colors: const [
                  Colors.green,
                  Colors.blue,
                  Colors.pink,
                  Colors.orange,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlassChip(IconData icon, String label, Color iconColor) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.deepPurple.shade900;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withOpacity(0.2)
            : Colors.deepPurple.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.3)
              : Colors.deepPurple.withOpacity(0.1),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _optionTile(
    String option,
    QuizState quizState,
    String correctAnswer,
    dynamic controller,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    bool isSelected = quizState.selectedAnswer == option;
    bool isAnswered = quizState.selectedAnswer != null;
    bool isCorrect = option == correctAnswer;

    Color color = isDark ? Colors.white.withOpacity(0.1) : Colors.white;
    Color borderColor = isDark ? Colors.white24 : Colors.black12;
    Color textColor = isDark ? Colors.white : Colors.black87;
    IconData? icon;
    Color iconColor = isDark ? Colors.white : Colors.black87;

    if (isAnswered) {
      if (isCorrect) {
        color = Colors.green.withOpacity(0.8);
        borderColor = Colors.greenAccent;
        icon = Icons.check_circle;
      } else if (isSelected) {
        color = Colors.red.withOpacity(0.8);
        borderColor = Colors.redAccent;
        icon = Icons.cancel;
      } else {
        color = isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade100;
        textColor = isDark ? Colors.white38 : Colors.black38;
      }
    }

    return GestureDetector(
      onTap: () => controller.selectAnswer(option),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: color,
          border: Border.all(color: borderColor, width: 1.5),
          borderRadius: BorderRadius.circular(16),
          boxShadow: isSelected || (isAnswered && isCorrect)
              ? [
                  BoxShadow(
                    color: borderColor.withOpacity(0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                option,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ),
            if (icon != null) Icon(icon, color: iconColor),
          ],
        ),
      ),
    );
  }

  void _listenToQuizState(BuildContext context, WidgetRef ref) {
    ref.listen<QuizState>(quizControllerProvider, (previous, next) {
      if (next.isQuizFinished && !(previous?.isQuizFinished ?? false)) {
        Navigator.pushReplacementNamed(context, "/result");
      }

      // Trigger confetti on correct answer
      if (next.selectedAnswer != null && previous?.selectedAnswer == null) {
        final question = next.currentQuestion;
        if (question != null && next.selectedAnswer == question.correctAnswer) {
          _confettiController.play();
        }
      }
    });
  }
}
