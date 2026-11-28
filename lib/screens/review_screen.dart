import 'package:flutter/material.dart';
import '../models/question.dart';
import '../services/answer_checker.dart';
import '../widgets/math_text.dart';
import 'suggestion_report_screen.dart';

class ReviewScreen extends StatefulWidget {
  final List<Question> questions;
  final List<int?> selectedAnswers;
  final List<List<int>> selectedMSQAnswers;
  final List<int> questionTimeSpent;
  final String initialFilter; // 'all', 'wrong', 'skipped', 'correct'

  const ReviewScreen({
    super.key,
    required this.questions,
    required this.selectedAnswers,
    required this.selectedMSQAnswers,
    this.questionTimeSpent = const [],
    this.initialFilter = 'all',
  });

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  late String _currentFilter;

  @override
  void initState() {
    super.initState();
    _currentFilter = widget.initialFilter;
  }

  @override
  Widget build(BuildContext context) {
    int totalCount = widget.questions.length;
    int correctCount = 0;
    int wrongCount = 0;
    int skippedCount = 0;

    final List<int> filteredIndices = [];

    for (int i = 0; i < widget.questions.length; i++) {
      final question = widget.questions[i];
      final selected = widget.selectedAnswers.length > i ? widget.selectedAnswers[i] : null;
      final msqSelected = widget.selectedMSQAnswers.length > i ? widget.selectedMSQAnswers[i] : <int>[];

      final isCorrect = AnswerChecker.isCorrect(
        isMSQ: question.isMSQ,
        selectedAnswer: selected,
        selectedAnswers: msqSelected,
        correctAnswer: question.correctAnswer,
        correctAnswers: question.correctAnswers,
      );

      final isNotAnswered = question.isMSQ ? msqSelected.isEmpty : selected == null;

      if (isNotAnswered) {
        skippedCount++;
      } else if (isCorrect) {
        correctCount++;
      } else {
        wrongCount++;
      }

      if (_currentFilter == 'all') {
        filteredIndices.add(i);
      } else if (_currentFilter == 'wrong' && !isNotAnswered && !isCorrect) {
        filteredIndices.add(i);
      } else if (_currentFilter == 'skipped' && isNotAnswered) {
        filteredIndices.add(i);
      } else if (_currentFilter == 'correct' && isCorrect) {
        filteredIndices.add(i);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('પ્રશ્નોનું સમીક્ષા (Review)'),
      ),
      body: Column(
        children: [
          // Filter Chips Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.grey.shade900
                : Colors.grey.shade100,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('all', '📋 બધા ($totalCount)', Colors.blue),
                  const SizedBox(width: 8),
                  _buildFilterChip('wrong', '❌ ખોટા ($wrongCount)', Colors.red),
                  const SizedBox(width: 8),
                  _buildFilterChip('skipped', '⚪ બાકી ($skippedCount)', Colors.orange),
                  const SizedBox(width: 8),
                  _buildFilterChip('correct', '✅ સાચા ($correctCount)', Colors.green),
                ],
              ),
            ),
          ),
          
          Expanded(
            child: filteredIndices.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _currentFilter == 'wrong'
                              ? Icons.check_circle_outline
                              : Icons.inbox_outlined,
                          size: 64,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _currentFilter == 'wrong'
                              ? 'એકપણ ખોટો પ્રશ્ન નથી!'
                              : 'કોઈ પ્રશ્નો મળ્યા નથી.',
                          style: const TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredIndices.length,
                    itemBuilder: (context, index) {
                      final originalIndex = filteredIndices[index];
                      final question = widget.questions[originalIndex];
                      final selected = widget.selectedAnswers.length > originalIndex ? widget.selectedAnswers[originalIndex] : null;
                      final msqSelected = widget.selectedMSQAnswers.length > originalIndex ? widget.selectedMSQAnswers[originalIndex] : <int>[];

                      final isCorrect = AnswerChecker.isCorrect(
                        isMSQ: question.isMSQ,
                        selectedAnswer: selected,
                        selectedAnswers: msqSelected,
                        correctAnswer: question.correctAnswer,
                        correctAnswers: question.correctAnswers,
                      );

                      bool isNotAnswered = question.isMSQ 
                          ? msqSelected.isEmpty 
                          : selected == null;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: isNotAnswered
                                ? Colors.grey.shade300
                                : isCorrect
                                    ? Colors.green.shade300
                                    : Colors.red.shade400,
                            width: isCorrect || isNotAnswered ? 1 : 1.8,
                          ),
                        ),
                        color: (!isCorrect && !isNotAnswered)
                            ? Colors.red.shade50.withValues(alpha: 0.25)
                            : null,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Q${originalIndex + 1}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blue,
                                    ),
                                  ),
                                  Flexible(
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          if (widget.questionTimeSpent.length > originalIndex && widget.questionTimeSpent[originalIndex] > 0)
                                            Container(
                                              margin: const EdgeInsets.only(right: 8),
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: Colors.blue.shade50,
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                '⏱️ ${widget.questionTimeSpent[originalIndex]}s',
                                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blue.shade800),
                                              ),
                                            ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: isNotAnswered
                                                  ? Colors.grey.shade200
                                                  : isCorrect
                                                      ? Colors.green.shade100
                                                      : Colors.red.shade100,
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              isNotAnswered
                                                  ? 'Skipped'
                                                  : isCorrect
                                                      ? 'Correct'
                                                      : 'Wrong',
                                              style: TextStyle(
                                                color: isNotAnswered
                                                    ? Colors.grey
                                                    : isCorrect
                                                        ? Colors.green
                                                        : Colors.red,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.report_problem_outlined, size: 18, color: Colors.orange),
                                            tooltip: 'Report Question',
                                            onPressed: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) => SuggestionReportScreen(
                                                    initialCategory: 'Wrong MCQ / Answer',
                                                    subject: question.subject,
                                                    topic: question.subTopic,
                                                    questionId: question.id,
                                                    questionText: question.question,
                                                    currentScreen: 'ReviewScreen',
                                                  ),
                                                ),
                                              );
                                            },
                                            constraints: const BoxConstraints(),
                                            padding: const EdgeInsets.only(left: 8),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),

                              if (question.subTopic.isNotEmpty)
                                Container(
                                  margin: const EdgeInsets.only(bottom: 6),
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade50,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '📌 ${question.subTopic}',
                                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Colors.blue.shade900),
                                  ),
                                ),

                              if (question.isPYQ && question.examSource != null && question.examSource!.isNotEmpty)
                                Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).brightness == Brightness.dark
                                        ? Colors.amber.shade900.withValues(alpha: 0.4)
                                        : Colors.amber.shade100,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Theme.of(context).brightness == Brightness.dark
                                          ? Colors.amberAccent
                                          : Colors.amber.shade400,
                                    ),
                                  ),
                                  child: Wrap(
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    spacing: 6,
                                    children: [
                                      Icon(
                                        Icons.verified,
                                        size: 15,
                                        color: Theme.of(context).brightness == Brightness.dark
                                            ? Colors.amberAccent
                                            : Colors.amber.shade900,
                                      ),
                                      Text(
                                        '🏛️ ${question.examSource}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: Theme.of(context).brightness == Brightness.dark
                                              ? Colors.amberAccent
                                              : Colors.amber.shade900,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              
                              if (question.gujaratiQuestion.isNotEmpty) ...[
                                MathText(
                                  question.gujaratiQuestion,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blueAccent,
                                  ),
                                ),
                                const SizedBox(height: 4),
                              ],

                              MathText(
                                question.question,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const Divider(height: 24),
                              
                              const Text(
                                'Your Answer:',
                                style: TextStyle(fontSize: 13, color: Colors.grey),
                              ),
                              const SizedBox(height: 4),
                              _buildUserAnswer(question, selected, msqSelected),
                              
                              const SizedBox(height: 12),
                              
                              const Text(
                                'Correct Answer:',
                                style: TextStyle(fontSize: 13, color: Colors.grey),
                              ),
                              const SizedBox(height: 4),
                              _buildCorrectAnswer(question),
                              
                              if (question.explanation.isNotEmpty) ...[
                                const Divider(height: 24),
                                const Text(
                                  'Explanation:',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blueGrey,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                MathText(
                                  question.explanation,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String filterKey, String label, Color activeColor) {
    final isSelected = _currentFilter == filterKey;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? Colors.white : Colors.black87,
          fontSize: 12.5,
        ),
      ),
      selected: isSelected,
      selectedColor: activeColor,
      onSelected: (bool selected) {
        if (selected) {
          setState(() {
            _currentFilter = filterKey;
          });
        }
      },
    );
  }

  Widget _buildUserAnswer(Question question, int? selected, List<int> msqSelected) {
    if (question.isMSQ) {
      if (msqSelected.isEmpty) {
        return const Text('— Not Answered', style: TextStyle(color: Colors.grey));
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: msqSelected.map((idx) {
          bool isActuallyCorrect = question.correctAnswers.contains(idx);
          return Row(
            children: [
              Icon(
                isActuallyCorrect ? Icons.check : Icons.close,
                size: 16,
                color: isActuallyCorrect ? Colors.green : Colors.red,
              ),
              const SizedBox(width: 4),
              Expanded(child: MathText(question.options[idx])),
            ],
          );
        }).toList(),
      );
    } else {
      if (selected == null || selected == -1) {
        return const Text('— Not Answered', style: TextStyle(color: Colors.grey));
      }
      bool isCorrect = selected == question.correctAnswer;
      return Row(
        children: [
          Icon(
            isCorrect ? Icons.check : Icons.close,
            size: 16,
            color: isCorrect ? Colors.green : Colors.red,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: MathText(
              '${String.fromCharCode(65 + selected)}. ${question.options[selected]}',
            ),
          ),
        ],
      );
    }
  }

  Widget _buildCorrectAnswer(Question question) {
    if (question.isMSQ) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: question.correctAnswers.map((idx) {
          return Row(
            children: [
              const Icon(Icons.check, size: 16, color: Colors.green),
              const SizedBox(width: 4),
              Expanded(child: MathText(question.options[idx])),
            ],
          );
        }).toList(),
      );
    } else {
      return Row(
        children: [
          const Icon(Icons.check, size: 16, color: Colors.green),
          const SizedBox(width: 4),
          Expanded(
            child: MathText(
              '${String.fromCharCode(65 + question.correctAnswer)}. ${question.options[question.correctAnswer]}',
            ),
          ),
        ],
      );
    }
  }
}

