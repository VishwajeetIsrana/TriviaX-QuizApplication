import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/admin_provider.dart';
import '../model/admin_question_model.dart';

class AdminScreen extends ConsumerStatefulWidget {
  const AdminScreen({super.key});

  @override
  ConsumerState<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends ConsumerState<AdminScreen> {
  final questionController = TextEditingController();
  final optionControllers =
      List.generate(4, (_) => TextEditingController());

  int correctIndex = 0;
  int? _editingIndex;

  @override
  void dispose() {
    questionController.dispose();
    for (var c in optionControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _clearForm() {
    questionController.clear();
    for (var c in optionControllers) {
      c.clear();
    }
    setState(() {
      correctIndex = 0;
      _editingIndex = null;
    });
  }

  void _loadQuestionForEdit(int index, AdminQuestionModel question) {
    questionController.text = question.question;
    for (int i = 0; i < 4; i++) {
      optionControllers[i].text = question.options[i];
    }
    setState(() {
      correctIndex = question.options.indexOf(question.correctAnswer);
      if (correctIndex == -1) correctIndex = 0;
      _editingIndex = index;
    });
  }

  void _addQuestion() {
    if (questionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a question"), backgroundColor: Colors.redAccent),
      );
      return;
    }

    final options = optionControllers.map((e) => e.text).toList();

    if (options.any((o) => o.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all options"), backgroundColor: Colors.redAccent),
      );
      return;
    }

    final question = AdminQuestionModel(
      question: questionController.text,
      options: options,
      correctAnswer: options[correctIndex],
    );

    if (_editingIndex != null) {
      ref.read(adminControllerProvider.notifier).editQuestion(_editingIndex!, question);
    } else {
      ref.read(adminControllerProvider.notifier).addQuestion(question);
    }

    _clearForm();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_editingIndex != null ? "Question updated!" : "Question added successfully!"),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.deepPurple.shade900;
    final cardColor = isDark ? Colors.white.withOpacity(0.1) : Colors.white;
    final borderColor = isDark ? Colors.white24 : Colors.deepPurple.withOpacity(0.1);

    final adminState = ref.watch(adminControllerProvider);
    final adminController = ref.read(adminControllerProvider.notifier);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text("Quiz Builder",
            style: TextStyle(
                color: textColor, fontWeight: FontWeight.w900, letterSpacing: 1)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: textColor),
        actions: [
          if (adminState.questions.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_rounded, color: Colors.redAccent),
              onPressed: () => adminController.clearAll(),
              tooltip: "Clear All",
            )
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
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      /// Question Input Card
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: borderColor),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Create New Question",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 20),
                            TextField(
                              controller: questionController,
                              style: TextStyle(color: textColor),
                              maxLines: 2,
                              minLines: 1,
                              decoration: InputDecoration(
                                labelText: "Question Text",
                                labelStyle: TextStyle(
                                    color: isDark
                                        ? Colors.white60
                                        : Colors.deepPurple.shade300),
                                filled: true,
                                fillColor: isDark
                                    ? Colors.black26
                                    : Colors.deepPurple.shade50,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide.none,
                                ),
                                prefixIcon: Icon(Icons.help_outline_rounded,
                                    color: isDark
                                        ? Colors.white60
                                        : Colors.deepPurple),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              "Options (Select correct answer)",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? Colors.white70
                                    : Colors.deepPurple.shade700,
                              ),
                            ),
                            const SizedBox(height: 12),
                            // Options
                            ...List.generate(4, (index) {
                              bool isSelected = correctIndex == index;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Row(
                                  children: [
                                    GestureDetector(
                                      onTap: () =>
                                          setState(() => correctIndex = index),
                                      child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 200),
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                            color: isSelected
                                                ? Colors.greenAccent
                                                : (isDark
                                                    ? Colors.white10
                                                    : Colors.grey.shade200),
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                                color: isSelected
                                                    ? Colors.green
                                                    : Colors.transparent,
                                                width: 2)),
                                        child: Icon(
                                          Icons.check,
                                          color: isSelected
                                              ? Colors.white
                                              : Colors.transparent,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: TextField(
                                        controller: optionControllers[index],
                                        style: TextStyle(color: textColor),
                                        decoration: InputDecoration(
                                          hintText: "Option ${index + 1}",
                                          hintStyle: TextStyle(
                                              color: isDark
                                                  ? Colors.white30
                                                  : Colors.black26),
                                          filled: true,
                                          fillColor: isDark
                                              ? Colors.black26
                                              : Colors.white,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  horizontal: 16, vertical: 14),
                                          border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            borderSide: BorderSide.none,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                if (_editingIndex != null)
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.only(right: 12),
                                      child: OutlinedButton(
                                        onPressed: _clearForm,
                                        style: OutlinedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(vertical: 18),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                          side: BorderSide(color: Colors.redAccent.withOpacity(0.5)),
                                        ),
                                        child: const Text("Cancel", style: TextStyle(color: Colors.redAccent)),
                                      ),
                                    ),
                                  ),
                                Expanded(
                                  flex: 2,
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: isDark
                                          ? Colors.deepPurpleAccent
                                          : Colors.deepPurple,
                                      foregroundColor: Colors.white,
                                      padding:
                                          const EdgeInsets.symmetric(vertical: 18),
                                      elevation: 8,
                                      shadowColor:
                                          Colors.deepPurple.withOpacity(0.4),
                                      shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(16)),
                                    ),
                                    onPressed: _addQuestion,
                                    icon: Icon(_editingIndex != null ? Icons.save_as_rounded : Icons.add_circle_outline_rounded),
                                    label: Text(_editingIndex != null ? "Update Question" : "Add to Quiz",
                                        style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold)),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 32),

                      /// Created Questions List
                      Row(
                        children: [
                          Icon(Icons.list_alt_rounded, color: textColor),
                          const SizedBox(width: 8),
                          Text(
                            "Questions Added (${adminState.questions.length})",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      if (adminState.questions.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(40),
                          alignment: Alignment.center,
                          child: Column(
                            children: [
                              Icon(Icons.post_add_rounded,
                                  size: 60,
                                  color: isDark
                                      ? Colors.white24
                                      : Colors.black12),
                              const SizedBox(height: 16),
                              Text(
                                "No questions yet",
                                style: TextStyle(
                                    color: isDark
                                        ? Colors.white38
                                        : Colors.black38),
                              ),
                            ],
                          ),
                        )
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: adminState.questions.length,
                          itemBuilder: (context, index) {
                            final q = adminState.questions[index];

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: cardColor,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: borderColor),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 8),
                                title: Text(q.question,
                                    style: TextStyle(
                                        color: textColor,
                                        fontWeight: FontWeight.bold)),
                                subtitle: Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.check_circle_outline,
                                          size: 16, color: Colors.green),
                                      const SizedBox(width: 4),
                                      Text(q.correctAnswer,
                                          style: TextStyle(
                                              color: isDark
                                                  ? Colors.white70
                                                  : Colors.black54,
                                              fontWeight: FontWeight.w500)),
                                    ],
                                  ),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit_rounded, color: Colors.blueAccent),
                                      onPressed: () {
                                        _loadQuestionForEdit(index, q);
                                      },
                                      tooltip: "Edit",
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                                      onPressed: () {
                                        adminController.deleteQuestion(index);
                                      },
                                      tooltip: "Delete",
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                        
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
