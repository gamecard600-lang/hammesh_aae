import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/exam_result.dart';
import '../models/progress.dart';
import '../models/question.dart';
import '../services/answer_checker.dart';
import '../services/progress_service.dart';
import '../services/local_storage_service.dart';
import '../services/question_service.dart';
import '../services/score_calculator.dart';
import 'review_screen.dart';
import 'question_practice_screen.dart';
import '../widgets/math_text.dart';

class ResultScreen extends StatefulWidget {
  final ExamResult result;

  const ResultScreen({
    super.key,
    required this.result,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  String? _nextSubject;
  String? _nextSubTopic;
  bool _isLoadingNextTest = false;

  @override
  void initState() {
    super.initState();
    _saveResult();
    _findNextTopic();
  }

  Future<void> _saveResult() async {
    final progress = Progress(
      subject: widget.result.subject,
      subTopic: widget.result.subTopic,
      totalQuestions: widget.result.totalQuestions,
      correctAnswers: widget.result.correct,
      wrongAnswers: widget.result.wrong,
      attemptedQuestions: widget.result.correct + widget.result.wrong,
    );

    await ProgressService.saveProgress(progress);

    if (widget.result.correct > 0 || widget.result.percentage >= 40) {
      await LocalStorageService.markTopicCompleted(
        widget.result.subject,
        widget.result.subTopic,
      );
    }
  }

  Future<void> _findNextTopic() async {
    final currentSubj = widget.result.subject.trim();
    final currentTopic = widget.result.subTopic.trim();

    try {
      final String response = await rootBundle
          .loadString('assets/study_material/master_study_material.json');
      final List<dynamic> masterData = json.decode(response);

      int currSubjIdx = -1;
      int currTopicIdx = -1;

      for (int i = 0; i < masterData.length; i++) {
        final subjObj = masterData[i];
        if (subjObj['subject']?.toString().trim().toLowerCase() ==
            currentSubj.toLowerCase()) {
          currSubjIdx = i;
          final topics = subjObj['topics'] as List<dynamic>? ?? [];
          for (int j = 0; j < topics.length; j++) {
            if (topics[j]['topic']?.toString().trim().toLowerCase() ==
                currentTopic.toLowerCase()) {
              currTopicIdx = j;
              break;
            }
          }
          break;
        }
      }

      if (currSubjIdx != -1) {
        final topics =
            masterData[currSubjIdx]['topics'] as List<dynamic>? ?? [];
        if (currTopicIdx != -1 && currTopicIdx < topics.length - 1) {
          if (mounted) {
            setState(() {
              _nextSubject = currentSubj;
              _nextSubTopic =
                  topics[currTopicIdx + 1]['topic']?.toString().trim();
            });
          }
        } else if (currSubjIdx < masterData.length - 1) {
          final nextSubjObj = masterData[currSubjIdx + 1];
          final nextTopics = nextSubjObj['topics'] as List<dynamic>? ?? [];
          if (nextTopics.isNotEmpty) {
            if (mounted) {
              setState(() {
                _nextSubject = nextSubjObj['subject']?.toString().trim();
                _nextSubTopic = nextTopics[0]['topic']?.toString().trim();
              });
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Error finding next topic in ResultScreen: $e');
    }
  }

  Future<void> _launchNextTopicTest() async {
    if (_nextSubject == null || _nextSubTopic == null) return;

    setState(() {
      _isLoadingNextTest = true;
    });

    try {
      final nextQuestions = await QuestionService.loadQuestionsBySubTopic(
          _nextSubject!, _nextSubTopic!);

      if (!mounted) return;

      if (nextQuestions.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('⚠️ $_nextSubTopic માટે પ્રશ્નો લોડ થઈ શક્યા નથી.')),
        );
        setState(() {
          _isLoadingNextTest = false;
        });
        return;
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => QuestionPracticeScreen(
            questions: nextQuestions,
            subject: _nextSubject!,
            subTopic: _nextSubTopic!,
          ),
        ),
      );
    } catch (e) {
      debugPrint('Error launching next topic test: $e');
      if (mounted) {
        setState(() {
          _isLoadingNextTest = false;
        });
      }
    }
  }

  List<_SubTopicAnalysis> _getTopicAnalyses() {
    final Map<String, List<int>> topicMap = {};

    for (int i = 0; i < widget.result.questions.length; i++) {
      final q = widget.result.questions[i];
      final t = q.subTopic.trim().isNotEmpty
          ? q.subTopic.trim()
          : 'સામાન્ય પ્રશ્નો (General)';
      topicMap.putIfAbsent(t, () => []).add(i);
    }

    final List<_SubTopicAnalysis> list = [];

    topicMap.forEach((subTopic, indices) {
      final List<Question> topicQuestions = [];
      final List<Question> wrong = [];
      final List<Question> skipped = [];
      final List<Question> correct = [];
      int timeSpent = 0;

      for (int idx in indices) {
        final q = widget.result.questions[idx];
        topicQuestions.add(q);

        final sel = widget.result.selectedAnswers.length > idx
            ? widget.result.selectedAnswers[idx]
            : null;
        final msqSel = widget.result.selectedMSQAnswers.length > idx
            ? widget.result.selectedMSQAnswers[idx]
            : <int>[];
        final time = widget.result.questionTimeSpent.length > idx
            ? widget.result.questionTimeSpent[idx]
            : 0;
        timeSpent += time;

        final isNotAnswered = q.isMSQ ? msqSel.isEmpty : sel == null;
        final isCorrect = AnswerChecker.isCorrect(
          isMSQ: q.isMSQ,
          selectedAnswer: sel,
          selectedAnswers: msqSel,
          correctAnswer: q.correctAnswer,
          correctAnswers: q.correctAnswers,
        );

        if (isNotAnswered) {
          skipped.add(q);
        } else if (isCorrect) {
          correct.add(q);
        } else {
          wrong.add(q);
        }
      }

      list.add(_SubTopicAnalysis(
        subTopic: subTopic,
        questions: topicQuestions,
        wrongQuestions: wrong,
        skippedQuestions: skipped,
        correctQuestions: correct,
        totalTimeSpent: timeSpent,
      ));
    });

    return list;
  }

  List<_WrongQuestionDetail> _getWrongQuestions() {
    final List<_WrongQuestionDetail> wrongList = [];

    for (int i = 0; i < widget.result.questions.length; i++) {
      final q = widget.result.questions[i];
      final sel = widget.result.selectedAnswers.length > i
          ? widget.result.selectedAnswers[i]
          : null;
      final msqSel = widget.result.selectedMSQAnswers.length > i
          ? widget.result.selectedMSQAnswers[i]
          : <int>[];
      final time = widget.result.questionTimeSpent.length > i
          ? widget.result.questionTimeSpent[i]
          : 0;

      final isNotAnswered = q.isMSQ ? msqSel.isEmpty : sel == null;
      final isCorrect = AnswerChecker.isCorrect(
        isMSQ: q.isMSQ,
        selectedAnswer: sel,
        selectedAnswers: msqSel,
        correctAnswer: q.correctAnswer,
        correctAnswers: q.correctAnswers,
      );

      if (!isNotAnswered && !isCorrect) {
        wrongList.add(_WrongQuestionDetail(
          questionIndex: i,
          question: q,
          selectedAnswer: sel,
          selectedMSQAnswers: msqSel,
          timeSpent: time,
        ));
      }
    }

    return wrongList;
  }

  ScoreResult get _scoreResult => ScoreCalculator.calculate(
        totalQuestions: widget.result.totalQuestions,
        correct: widget.result.correct,
        wrong: widget.result.wrong,
        unattempted: widget.result.skipped,
        applyNegativeMarking: true,
      );

  @override
  Widget build(BuildContext context) {
    final scoreResult = _scoreResult;
    final topicAnalyses = _getTopicAnalyses();
    final wrongQuestions = _getWrongQuestions();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final double totalSec = widget.result.totalTimeSpent.toDouble();
    final double avgSecPerQ = widget.result.totalQuestions > 0
        ? totalSec / widget.result.totalQuestions
        : 0;

    final String topicDisplay = (widget.result.subTopic.trim().isNotEmpty &&
            widget.result.subTopic.trim().toLowerCase() != 'practice' &&
            widget.result.subTopic.trim().toLowerCase() != 'exam review')
        ? '${widget.result.subject} - ${widget.result.subTopic}'
        : widget.result.subject;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
      appBar: AppBar(
        title: const Text(
          'ટેસ્ટ પરિણામ અને વિશ્લેષણ',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: isDark ? Colors.white : Colors.black87,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Column(
          children: [
            // 1. Compact Trophy Circle Avatar
            CircleAvatar(
              radius: 34,
              backgroundColor: const Color(0xFFFFB800),
              child: const Icon(
                Icons.emoji_events_rounded,
                color: Colors.white,
                size: 38,
              ),
            ),
            const SizedBox(height: 8),

            // 2. Subject & SubTopic Header Title
            Text(
              topicDisplay,
              style: const TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2563EB),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),

            // 3. Card 1: 3-Column Summary Box (Score, Percentage, Grade) - Compact
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? const Color(0xFF334155) : const Color(0xFFBFDBFE),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${scoreResult.finalScore.toStringAsFixed(2)}/${scoreResult.maxMarks.toStringAsFixed(0)}',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: isDark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB),
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'મેળવેલ ગુણ',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Colors.white60 : Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: 30,
                    width: 1,
                    color: isDark ? Colors.white24 : Colors.blue.shade100,
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${scoreResult.netPercentage.toStringAsFixed(0)}%',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: isDark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB),
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'ટકા',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Colors.white60 : Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: 30,
                    width: 1,
                    color: isDark ? Colors.white24 : Colors.blue.shade100,
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          scoreResult.grade,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFD97706),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'રેન્ક/ગ્રેડ',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Colors.white60 : Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 4. Card 2: Negative Marking Breakdown Card (Yellow/Amber Card) - Compact
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? const Color(0xFF334155) : const Color(0xFFFDE68A),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.amber.withValues(alpha: 0.2) : Colors.amber.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.calculate_outlined, color: Color(0xFFD97706), size: 18),
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          '📊 ગુણ મેળવવાની ગણતરી (Negative Marking Breakdown)',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12.5,
                            color: Color(0xFFD97706),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Divider(height: 1, color: isDark ? Colors.white12 : const Color(0xFFFCD34D)),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '✅ સાચા પ્રશ્નો (+1.00):',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: isDark ? Colors.white70 : Colors.black87,
                          ),
                        ),
                      ),
                      Text(
                        '+${scoreResult.positiveMarks.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF10B981),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '❌ ખોટા પ્રશ્નો (-0.25):',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: isDark ? Colors.white70 : Colors.black87,
                          ),
                        ),
                      ),
                      Text(
                        '-${scoreResult.negativeMarks.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFEF4444),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 5. Card 3: 3 Metric Pills (Green, Red, Orange) - Compact
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF064E3B).withValues(alpha: 0.3) : const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isDark ? const Color(0xFF059669) : const Color(0xFFA7F3D0),
                        width: 1.2,
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF047857) : const Color(0xFFD1FAE5),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            color: isDark ? Colors.white : const Color(0xFF10B981),
                            size: 16,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${widget.result.correct}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF10B981),
                          ),
                        ),
                        const SizedBox(height: 1),
                        const Text(
                          'સાચા (+1.00)',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF10B981),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF7F1D1D).withValues(alpha: 0.3) : const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isDark ? const Color(0xFFDC2626) : const Color(0xFFFECACA),
                        width: 1.2,
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFFB91C1C) : const Color(0xFFFEE2E2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.close_rounded,
                            color: isDark ? Colors.white : const Color(0xFFEF4444),
                            size: 16,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${widget.result.wrong}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFEF4444),
                          ),
                        ),
                        const SizedBox(height: 1),
                        const Text(
                          'ખોટા (-0.25)',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFEF4444),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF78350F).withValues(alpha: 0.3) : const Color(0xFFFFFBEB),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isDark ? const Color(0xFFD97706) : const Color(0xFFFDE68A),
                        width: 1.2,
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFFB45309) : const Color(0xFFFEF3C7),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.remove_rounded,
                            color: isDark ? Colors.white : const Color(0xFFF59E0B),
                            size: 16,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${widget.result.skipped}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFF59E0B),
                          ),
                        ),
                        const SizedBox(height: 1),
                        const Text(
                          'અનઆન્સ્ડ (0.00)',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFF59E0B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 6. Card 4: Speedometer & Cut-off Card (Light Blue Card) - Compact
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? const Color(0xFF334155) : const Color(0xFFBFDBFE),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(Icons.speed_rounded, color: Color(0xFF0D9488), size: 18),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'સરેરાશ સ્પીડ:',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        avgSecPerQ > 0 ? '${avgSecPerQ.toStringAsFixed(1)} સેકન્ડ/પ્રશ્ન' : '--',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF10B981),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '• સ્થિતિ: ${avgSecPerQ <= 54 ? "ઉત્તમ સ્પીડ (⚡ Fast)" : "મધ્યમ સ્પીડ (⏱ Moderate)"} (GSSSB માં 120 ગુણ/120 મિનિટ = 60 સેકન્ડ/પ્રશ્ન લક્ષ્યાંક)',
                    style: TextStyle(
                      fontSize: 10.5,
                      color: isDark ? Colors.white60 : Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Divider(height: 1, color: isDark ? Colors.white12 : const Color(0xFFBFDBFE)),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(Icons.outlined_flag_rounded, color: Color(0xFF2563EB), size: 16),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'GSSSB લક્ષ્યાંક Cut-off (${scoreResult.targetCutoffPercentage.toStringAsFixed(0)}%):',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: scoreResult.isCutoffPassed
                              ? const Color(0xFFD1FAE5)
                              : const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              scoreResult.isCutoffPassed ? Icons.gps_fixed : Icons.warning_amber_rounded,
                              size: 13,
                              color: scoreResult.isCutoffPassed ? const Color(0xFF059669) : const Color(0xFFDC2626),
                            ),
                            const SizedBox(width: 3),
                            Text(
                              scoreResult.isCutoffPassed ? 'PASSED' : 'NOT QUALIFIED',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                                color: scoreResult.isCutoffPassed ? const Color(0xFF059669) : const Color(0xFFDC2626),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 7. Weak Points Card (if any, or 100% accuracy banner if 0 wrong)
            _buildWeakPointsCard(topicAnalyses, scoreResult, isDark),
            const SizedBox(height: 12),

            // 8. Mistakes Deep Dive Card (if wrong questions exist)
            if (wrongQuestions.isNotEmpty) ...[
              _buildMistakesAnalysisCard(wrongQuestions, isDark),
              const SizedBox(height: 12),
            ],

            // 9. Smart AI Insights Card
            _buildSmartInsightsCard(scoreResult, isDark),
            const SizedBox(height: 18),

            // 10. Action Buttons Deck
            _buildActionButtonsDeck(wrongQuestions, isDark),
            const SizedBox(height: 18),
          ],
        ),
      ),
    );
  }

  // --- WEAK POINTS CARD ---
  Widget _buildWeakPointsCard(
      List<_SubTopicAnalysis> topicAnalyses, ScoreResult scoreResult, bool isDark) {
    final weakTopics =
        topicAnalyses.where((t) => t.wrongQuestions.isNotEmpty).toList();

    if (weakTopics.isEmpty) {
      if (widget.result.wrong > 0 || scoreResult.accuracy < 100) {
        return const SizedBox.shrink();
      }

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF064E3B).withValues(alpha: 0.4) : const Color(0xFFECFDF5),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark ? const Color(0xFF059669) : const Color(0xFFA7F3D0),
          ),
        ),
        child: const Row(
          children: [
            Icon(Icons.stars_rounded, color: Color(0xFF10B981), size: 22),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'ખૂબ સરસ! આ ટેસ્ટના દરેક સબ-ટોપિકમાં 100% એક્યુરેસી જાળવી છે.',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12.5,
                  color: Color(0xFF10B981),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.orange,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'સુધારવાની જરૂરિયાતવાળા સબ-ટોપિક્સ',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...weakTopics.map((t) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '• ${t.subTopic}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: isDark ? Colors.white70 : const Color(0xFF334155),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF4444).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${t.wrongQuestions.length} ભૂલો',
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: Color(0xFFEF4444),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  // --- MISTAKES ANALYSIS CARD ---
  Widget _buildMistakesAnalysisCard(
      List<_WrongQuestionDetail> wrongQuestions, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.error_outline_rounded,
                  color: Colors.red,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'ખોટા પડેલા પ્રશ્નોનું વિશ્લેષણ (${wrongQuestions.length})',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...wrongQuestions.take(4).map((w) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF0F172A)
                        : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF334155)
                          : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      MathText(
                        'પ્રશ્ન ${w.questionIndex + 1}: ${w.question.gujaratiQuestion}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : const Color(0xFF1E293B),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: MathText(
                              'તમારો જવાબ: ${w.selectedAnswer != null && w.selectedAnswer! < w.question.options.length ? w.question.options[w.selectedAnswer!] : "N/A"}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFFEF4444),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: MathText(
                              'સાચો જવાબ: ${w.question.correctAnswer < w.question.options.length ? w.question.options[w.question.correctAnswer] : "N/A"}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF10B981),
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              )),
          if (wrongQuestions.length > 4) ...[
            const SizedBox(height: 4),
            Text(
              '+ વધુ ${wrongQuestions.length - 4} ખોટા પ્રશ્નો સમીક્ષા સ્ક્રીનમાં જુઓ...',
              style: TextStyle(
                fontSize: 11,
                color: isDark ? Colors.white54 : Colors.grey.shade600,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // --- SMART AI INSIGHTS CARD ---
  Widget _buildSmartInsightsCard(ScoreResult scoreRes, bool isDark) {
    final List<String> tips = [];
    final netPct = scoreRes.netPercentage;
    final cutoff = scoreRes.targetCutoffPercentage;

    if (netPct >= 80) {
      tips.add('🎯 ઉત્કૃષ્ટ પરફોર્મન્સ! તમારી તૈયારી ખૂબ મજબૂત છે. હવે ઝડપ જાળવી રાખીને મોક ટેસ્ટ આપતા રહો.');
    } else if (netPct >= cutoff) {
      tips.add('👍 સારો પ્રયાસ! GSSSB Cut-off ક્વોલિફાય થયો છે. થોડું વધુ રિવિઝન કરવાથી તમે 80%+ સુધી પહોંચી શકશો.');
    } else {
      tips.add('⚠️ GSSSB Cut-off લક્ષ્યાંક (${cutoff.toStringAsFixed(0)}%) કરતાં સ્કોર ઓછો છે. આ ટોપિકમાં હજુ વધુ કન્સેપ્ટ રિવિઝનની જરૂર છે.');
    }

    if (widget.result.wrong > widget.result.correct) {
      tips.add('⚠️ નેગેટિવ માર્કિંગથી બચવા માટે શંકાસ્પદ પ્રશ્નોમાં ગેસવર્ક ટાળો.');
    }

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF1E1B4B), const Color(0xFF0F172A)]
              : [const Color(0xFFFEF3C7), const Color(0xFFFFFBEB)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF4338CA) : const Color(0xFFFDE68A),
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, color: Colors.amber, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '💡 સ્માર્ટ AI સૂચનો (Tips)',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                    color: isDark ? Colors.amberAccent : const Color(0xFF78350F),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...tips.map((tip) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  tip,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: isDark ? Colors.white70 : const Color(0xFF92400E),
                  ),
                ),
              )),
        ],
      ),
    );
  }

  // --- ACTION BUTTONS DECK ---
  Widget _buildActionButtonsDeck(
      List<_WrongQuestionDetail> wrongQuestions, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (wrongQuestions.isNotEmpty) ...[
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFEA580C), Color(0xFFD97706)],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFEA580C).withValues(alpha: 0.35),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ElevatedButton.icon(
              onPressed: () {
                final wrongList =
                    wrongQuestions.map((w) => w.question).toList();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => QuestionPracticeScreen(
                      questions: wrongList,
                      subject: widget.result.subject,
                      subTopic:
                          '${widget.result.subTopic} (Re-attempt Wrong MCQs)',
                      isPracticeRetry: true,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.replay_circle_filled_rounded,
                  size: 20, color: Colors.white),
              label: Text(
                '❌ ખોટા પડેલા MCQs સોલ્વ કરો (${wrongQuestions.length})',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],

        if (_nextSubTopic != null) ...[
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF059669), Color(0xFF10B981)],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF059669).withValues(alpha: 0.35),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ElevatedButton.icon(
              onPressed: _isLoadingNextTest ? null : _launchNextTopicTest,
              icon: _isLoadingNextTest
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.arrow_forward_rounded,
                      size: 20, color: Colors.white),
              label: Text(
                'આગામી ટોપિક ટેસ્ટ ➔ ($_nextSubTopic)',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: Colors.white,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],

        ElevatedButton.icon(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ReviewScreen(
                  questions: widget.result.questions,
                  selectedAnswers: widget.result.selectedAnswers,
                  selectedMSQAnswers: widget.result.selectedMSQAnswers,
                  questionTimeSpent: widget.result.questionTimeSpent,
                ),
              ),
            );
          },
          icon: const Icon(Icons.analytics_rounded, size: 20),
          label: const Text('તમામ પ્રશ્નોનું વિગતવાર સમીક્ષા જુઓ'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            backgroundColor: isDark ? const Color(0xFF3B82F6) : const Color(0xFF2563EB),
            foregroundColor: Colors.white,
            elevation: 2,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
          ),
        ),

        const SizedBox(height: 12),

        OutlinedButton.icon(
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => QuestionPracticeScreen(
                  questions: widget.result.questions,
                  subject: widget.result.subject,
                  subTopic: widget.result.subTopic,
                ),
              ),
            );
          },
          icon: const Icon(Icons.refresh_rounded, size: 20),
          label: const Text('આખી ટેસ્ટ પુન: આપો (Retake Full Test)'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            foregroundColor: isDark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7),
            side: BorderSide(
              color: isDark ? const Color(0xFF0284C7) : const Color(0xFFBAE6FD),
            ),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
          ),
        ),

        const SizedBox(height: 12),

        OutlinedButton.icon(
          onPressed: () =>
              Navigator.of(context).popUntil((route) => route.isFirst),
          icon: const Icon(Icons.home_rounded, size: 20),
          label: const Text('મુખ્ય સ્ક્રીન (Home) પર જાઓ'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            foregroundColor: isDark ? Colors.white70 : const Color(0xFF64748B),
            side: BorderSide(
              color: isDark ? const Color(0xFF475569) : const Color(0xFFCBD5E1),
            ),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
          ),
        ),
      ],
    );
  }
}

class _SubTopicAnalysis {
  final String subTopic;
  final List<Question> questions;
  final List<Question> wrongQuestions;
  final List<Question> skippedQuestions;
  final List<Question> correctQuestions;
  final int totalTimeSpent;

  _SubTopicAnalysis({
    required this.subTopic,
    required this.questions,
    required this.wrongQuestions,
    required this.skippedQuestions,
    required this.correctQuestions,
    required this.totalTimeSpent,
  });
}

class _WrongQuestionDetail {
  final int questionIndex;
  final Question question;
  final int? selectedAnswer;
  final List<int> selectedMSQAnswers;
  final int timeSpent;

  _WrongQuestionDetail({
    required this.questionIndex,
    required this.question,
    this.selectedAnswer,
    required this.selectedMSQAnswers,
    required this.timeSpent,
  });
}
