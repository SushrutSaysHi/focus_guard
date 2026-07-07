import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/questions.dart';
import '../providers/app_provider.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int currentQuestion = 0;
  int score = 0;
  bool answered = false;
  int? selectedIndex;

  void checkAnswer(int index) {
    if (answered) return;

    setState(() {
      answered = true;
      selectedIndex = index;

      if (index == questions[currentQuestion].correctIndex) {
        score++;
      }
    });
  }

  void nextQuestion() {
    if (currentQuestion == questions.length - 1) {
      finishQuiz();
      return;
    }

    setState(() {
      currentQuestion++;
      answered = false;
      selectedIndex = null;
    });
  }

  void finishQuiz() {
    if (score == questions.length) {
      context.read<AppProvider>().addBonusMinutes(10);
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text("Quiz Finished"),
        content: Text(
          score == questions.length
              ? "Perfect! You earned 10 extra minutes."
              : "You scored $score/${questions.length}.\nGet all answers correct to unlock extra time.",
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text("Done"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final question = questions[currentQuestion];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Question ${currentQuestion + 1}/${questions.length}",
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LinearProgressIndicator(
              value: (currentQuestion + 1) / questions.length,
            ),

            const SizedBox(height: 30),

            Text(
              question.question,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 25),

            ...List.generate(question.options.length, (index) {
              final correct = question.correctIndex == index;

              Color? color;

              if (answered) {
                if (correct) {
                  color = Colors.green;
                } else if (selectedIndex == index) {
                  color = Colors.red;
                }
              }

              return Container(
                margin: const EdgeInsets.only(bottom: 15),
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                    padding: const EdgeInsets.all(18),
                  ),
                  onPressed: answered
                      ? null
                      : () => checkAnswer(index),
                  child: Text(
                    question.options[index],
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              );
            }),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: answered ? nextQuestion : null,
                child: Text(
                  currentQuestion == questions.length - 1
                      ? "Finish"
                      : "Next",
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}