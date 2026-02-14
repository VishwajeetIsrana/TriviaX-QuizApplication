import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:triviax/core/theme/app_controller.dart';
import '../../../providers/quiz_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.deepPurple.shade900;
    final subTextColor = isDark ? Colors.white70 : Colors.deepPurple.shade700;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text("TriviaX",
            style: TextStyle(
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
                color: textColor)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          GetX<ThemeController>(
            builder: (controller) {
              return IconButton(
                icon: Icon(
                  controller.isDarkMode.value
                      ? Icons.light_mode_rounded
                      : Icons.dark_mode_rounded,
                  color: textColor,
                ),
                onPressed: () => controller.toggleTheme(),
              );
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [Colors.black, Colors.black]
                : [Colors.deepPurple.shade50, Colors.white],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                Text(
                  "Let's Play!",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Choose your difficulty level",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: subTextColor,
                  ),
                ),
                const SizedBox(height: 40),

                /// Easy Quiz
                _difficultyButton(
                  context,
                  ref,
                  label: "Easy",
                  difficulty: "easy",
                  color: Colors.green,
                  icon: Icons.sentiment_satisfied_alt_rounded,
                ),

                const SizedBox(height: 16),

                /// Medium Quiz
                _difficultyButton(
                  context,
                  ref,
                  label: "Medium",
                  difficulty: "medium",
                  color: Colors.orange,
                  icon: Icons.sentiment_neutral_rounded,
                ),

                const SizedBox(height: 16),

                /// Hard Quiz
                _difficultyButton(
                  context,
                  ref,
                  label: "Hard",
                  difficulty: "hard",
                  color: Colors.red,
                  icon: Icons.sentiment_very_dissatisfied_rounded,
                ),

                const SizedBox(height: 30),
                const Divider(color: Colors.white24),
                const SizedBox(height: 20),

                _secondaryButton(
                  context,
                  label: "Admin Quiz Creation",
                  icon: Icons.add_circle_outline_rounded,
                  onTap: () => Navigator.pushNamed(context, "/admin"),
                  isDark: isDark,
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Difficulty Button Widget
  Widget _difficultyButton(
    BuildContext context,
    WidgetRef ref, {
    required String label,
    required String difficulty,
    required Color color,
    required IconData icon,
  }) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        elevation: 8,
      ),
      onPressed: () async {
        await _startApiQuiz(context, ref, difficulty);
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _secondaryButton(
    BuildContext context, {
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        foregroundColor: isDark ? Colors.white : Colors.deepPurple,
        side: BorderSide(
            color: isDark ? Colors.white24 : Colors.deepPurple.withOpacity(0.2)),
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      onPressed: onTap,
      child: Column(
        children: [
          Icon(icon, size: 28),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  /// Start API Quiz Flow
  Future<void> _startApiQuiz(
    BuildContext context,
    WidgetRef ref,
    String difficulty,
  ) async {
    try {
      /// Show loading
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      /// Fetch API questions
      final questions =
          await ref.read(quizQuestionsProvider(difficulty).future);

      /// Load into quiz engine
      ref.read(quizControllerProvider.notifier).setQuestions(questions);

      Navigator.pop(context);

      /// Go to quiz screen
      Navigator.pushNamed(context, "/quiz");
    } catch (e) {
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Failed to load quiz. Try again."),
        ),
      );
    }
  }
}
