import 'package:flutter/material.dart';
import '../models/question.dart';
import '../services/answer_checker.dart';
import 'math_text.dart';

class QuestionExplanationWidget extends StatelessWidget {
  final Question question;
  final int? selectedAnswer;
  final List<int> selectedMSQAnswers;
  final bool isAnswered;

  const QuestionExplanationWidget({
    super.key,
    required this.question,
    this.selectedAnswer,
    this.selectedMSQAnswers = const [],
    this.isAnswered = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final isCorrect = AnswerChecker.isCorrect(
      isMSQ: question.isMSQ,
      selectedAnswer: selectedAnswer,
      selectedAnswers: selectedMSQAnswers,
      correctAnswer: question.correctAnswer,
      correctAnswers: question.correctAnswers,
    );

    final String correctOptionText = question.options.length > question.correctAnswer
        ? '${String.fromCharCode(65 + question.correctAnswer)}) ${question.options[question.correctAnswer]}'
        : 'N/A';

    final String selectedOptionText = selectedAnswer != null && question.options.length > selectedAnswer!
        ? '${String.fromCharCode(65 + selectedAnswer!)}) ${question.options[selectedAnswer!]}'
        : 'કોઈ જવાબ પસંદ કરેલ નથી';

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3) : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: !isAnswered
              ? Colors.orange.shade300
              : isCorrect
                  ? Colors.green.shade400
                  : Colors.red.shade300,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status Header
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    !isAnswered
                        ? Icons.help_outline_rounded
                        : isCorrect
                            ? Icons.check_circle_outline_rounded
                            : Icons.cancel_outlined,
                    color: !isAnswered
                        ? Colors.orange
                        : isCorrect
                            ? Colors.green
                            : Colors.red,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      !isAnswered
                          ? 'જવાબ આપ્યો નથી (Skipped)'
                          : isCorrect
                              ? 'સાચો જવાબ! (Correct Answer)'
                              : 'ખોટો જવાબ! (Wrong Answer)',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: !isAnswered
                            ? Colors.orange.shade800
                            : isCorrect
                                ? Colors.green.shade700
                                : Colors.red.shade700,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              if (question.isPYQ || question.isExpectedQuestion)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: question.isVerifiedPyq
                        ? Colors.green.shade50
                        : question.isExpectedQuestion
                            ? Colors.purple.shade50
                            : Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: question.isVerifiedPyq
                          ? Colors.green.shade300
                          : question.isExpectedQuestion
                              ? Colors.purple.shade300
                              : Colors.orange.shade300,
                    ),
                  ),
                  child: Text(
                    '${question.pyqVerificationLabel}${question.examSource != null ? " • ${question.examSource}" : ""}',
                    style: TextStyle(
                      fontSize: 10.5,
                      color: question.isVerifiedPyq
                          ? Colors.green.shade800
                          : question.isExpectedQuestion
                              ? Colors.purple.shade800
                              : Colors.orange.shade900,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // Topic Badge
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '📌 Topic: ${question.subject} • ${question.subTopic}',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blue.shade900),
            ),
          ),

          // Correct Answer Display
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'સાચો વિકલ્પ: ',
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.teal, fontSize: 14),
              ),
              const SizedBox(height: 2),
              MathText(
                correctOptionText,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
            ],
          ),

          if (!isCorrect && isAnswered) ...[
            const SizedBox(height: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'તમારો પસંદ કરેલ જવાબ: ',
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent, fontSize: 14),
                ),
                const SizedBox(height: 2),
                MathText(
                  selectedOptionText,
                  style: const TextStyle(fontWeight: FontWeight.normal, fontSize: 14),
                ),
              ],
            ),
          ],

          const Divider(height: 24),

          // Detailed Explanation Text
          const Text(
            'સ્પષ્ટીકરણ અને ગણતરી (Step-by-Step Explanation):',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.blueGrey),
          ),
          const SizedBox(height: 6),
          MathText(
            question.explanation.isNotEmpty ? question.explanation : 'આ પ્રશ્ન માટે સત્તાવાર સમજુતી ઉપલબ્ધ છે.',
            style: TextStyle(
              fontSize: 14,
              height: 1.45,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.9),
            ),
          ),

          if (question.officialPdfRef != null || question.officialAnswerKeyRef != null || question.originalQuestionNo != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.teal.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.teal.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.verified_user_outlined, size: 14, color: Colors.teal),
                      SizedBox(width: 4),
                      Text('Official Exam Source & Verification Record', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Colors.teal)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  if (question.originalQuestionNo != null)
                    Text('• Question No: ${question.originalQuestionNo}', style: TextStyle(fontSize: 11, color: Colors.teal.shade900)),
                  if (question.officialPdfRef != null)
                    Text('• Source Paper: ${question.officialPdfRef}', style: TextStyle(fontSize: 11, color: Colors.teal.shade900)),
                  if (question.officialAnswerKeyRef != null)
                    Text('• Answer Key Ref: ${question.officialAnswerKeyRef}', style: TextStyle(fontSize: 11, color: Colors.teal.shade900)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
