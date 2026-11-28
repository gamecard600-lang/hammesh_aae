import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/question.dart';
import '../models/question_status.dart';
import '../models/exam_result.dart';
import '../models/practice_mode.dart';
import '../models/test_session.dart';
import '../services/answer_checker.dart';
import '../services/bookmark_service.dart';
import '../services/mistake_service.dart';
import '../services/local_storage_service.dart';
import '../services/question_service.dart';
import '../services/score_calculator.dart';
import '../models/mistake.dart';
import '../models/exam_history.dart';
import '../services/competition_service.dart';
import '../models/ai_context.dart';
import '../widgets/question_explanation_widget.dart';
import '../widgets/math_text.dart';
import 'ai_assistant/ai_chat_dialog.dart';
import 'result_screen.dart';
import 'suggestion_report_screen.dart';

class QuestionPracticeScreen extends StatefulWidget {
  final List<Question> questions;
  final String subject;
  final String? subTopic;
  final PracticeConfig config;
  final TestSession? restoredSession;
  final bool isPracticeRetry;

  const QuestionPracticeScreen({
    super.key,
    required this.questions,
    required this.subject,
    this.subTopic,
    this.config = PracticeConfig.practice,
    this.restoredSession,
    this.isPracticeRetry = false,
  });

  @override
  State<QuestionPracticeScreen> createState() => _QuestionPracticeScreenState();
}

class _QuestionPracticeScreenState extends State<QuestionPracticeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late List<Question> activeQuestions;
  int currentIndex = 0;

  final List<int?> selectedAnswers = [];
  final List<List<int>> selectedMSQAnswers = [];
  final List<int> questionTimeSpentSeconds = [];
  late DateTime _questionStartTime;
  late DateTime _testStartTime;
  late List<QuestionStatus> statuses;
  final Set<int> bookmarkedIds = {};
  final Map<String, int> topicMistakesMap = {};
  final Set<int> recordedMistakeQuestionIds = {};

  bool showInstantAnswer = false;
  Timer? _timer;
  int remainingSeconds = 30 * 60; // Default 30 mins
  bool isSubmitting = false;

  void _recordCurrentQuestionTime() {
    final elapsed = DateTime.now().difference(_questionStartTime).inSeconds;
    if (currentIndex < questionTimeSpentSeconds.length) {
      questionTimeSpentSeconds[currentIndex] += elapsed;
    }
    _questionStartTime = DateTime.now();
  }

  @override
  void initState() {
    super.initState();
    _questionStartTime = DateTime.now();
    _testStartTime = DateTime.now();

    if (widget.restoredSession != null) {
      final session = widget.restoredSession!;
      activeQuestions = List.from(session.questions);
      currentIndex = session.currentIndex;
      selectedAnswers.addAll(session.selectedAnswers);
      selectedMSQAnswers.addAll(session.selectedMSQAnswers);
      statuses = List.from(session.statuses);
      questionTimeSpentSeconds.addAll(session.questionTimeSpentSeconds);
      remainingSeconds = session.remainingSeconds;
    } else {
      activeQuestions = List.from(widget.questions);
      if (widget.config.questionLimit != null && activeQuestions.length > widget.config.questionLimit!) {
        activeQuestions.shuffle();
        activeQuestions = activeQuestions.take(widget.config.questionLimit!).toList();
      }

      selectedAnswers.addAll(List<int?>.filled(activeQuestions.length, null));
      questionTimeSpentSeconds.addAll(List<int>.filled(activeQuestions.length, 0));
      selectedMSQAnswers.addAll(List.generate(activeQuestions.length, (_) => <int>[]));
      statuses = List.generate(activeQuestions.length, (_) => QuestionStatus.unanswered);

      if (widget.config.timerEnabled) {
        remainingSeconds = (widget.config.durationMinutes != null)
            ? widget.config.durationMinutes! * 60
            : (activeQuestions.length * 60);
      }
    }

    _loadSavedData();

    if (widget.config.timerEnabled) {
      _startTimer();
    }
  }

  Future<void> _autoSaveSession() async {
    final session = TestSession(
      id: widget.restoredSession?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      sessionType: widget.config.mode == PracticeMode.mockTest ? 'mockTest' : 'practice',
      subject: widget.subject,
      subTopic: widget.subTopic,
      config: widget.config,
      questions: activeQuestions,
      currentIndex: currentIndex,
      selectedAnswers: selectedAnswers,
      selectedMSQAnswers: selectedMSQAnswers,
      statuses: statuses,
      questionTimeSpentSeconds: questionTimeSpentSeconds,
      remainingSeconds: remainingSeconds,
      lastUpdated: DateTime.now().toIso8601String(),
    );
    await LocalStorageService.saveTestSession(session);
  }

  Future<void> _loadSavedData() async {
    final bookmarks = await BookmarkService.loadBookmarks();
    final topicMistakes = await LocalStorageService.loadTopicMistakes();
    if (mounted) {
      setState(() {
        bookmarkedIds.addAll(bookmarks.map((q) => q.id));
        topicMistakesMap.addAll(topicMistakes);
      });
    }
  }

  Future<void> toggleBookmark(Question question) async {
    await BookmarkService.toggleBookmark(question);
    setState(() {
      if (bookmarkedIds.contains(question.id)) {
        bookmarkedIds.remove(question.id);
      } else {
        bookmarkedIds.add(question.id);
      }
    });
  }

  Future<void> _confirmDeleteCurrentQuestion() async {
    if (activeQuestions.isEmpty) return;
    final question = currentQuestion;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.delete_forever, color: Colors.red),
            SizedBox(width: 8),
            Text('પ્રશ્ન ડીલીટ કરો (Delete MCQ)'),
          ],
        ),
        content: Text(
          'શું તમે આ પ્રશ્નને (ID: ${question.id}) કાયમી ધોરણે ડીલીટ કરવા માંગો છો?\n\n'
          'ડીલીટ કર્યા પછી આ પ્રશ્ન તમને ફરી ક્યારેય ટેસ્ટ કે વિષય પ્રેક્ટિસમાં દેખાશે નહીં.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('રદ કરો (Cancel)'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('ડીલીટ કરો (Delete)'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await QuestionService.deleteQuestion(question);
      if (!mounted) return;

      setState(() {
        activeQuestions.removeAt(currentIndex);
        selectedAnswers.removeAt(currentIndex);
        selectedMSQAnswers.removeAt(currentIndex);
        questionTimeSpentSeconds.removeAt(currentIndex);
        statuses.removeAt(currentIndex);

        if (activeQuestions.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('બધા પ્રશ્નો ડીલીટ થઈ ગયા છે!'),
              backgroundColor: Colors.orange,
            ),
          );
          Navigator.pop(context);
          return;
        }

        if (currentIndex >= activeQuestions.length) {
          currentIndex = activeQuestions.length - 1;
        }
        _questionStartTime = DateTime.now();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('પ્રશ્ન (ID: ${question.id}) સફળતાપૂર્વક ડીલીટ કરાયો.'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (remainingSeconds <= 0) {
          timer.cancel();
          submitExam(autoSubmit: true);
        } else {
          setState(() {
            remainingSeconds--;
          });
          if (remainingSeconds % 15 == 0) {
            _autoSaveSession();
          }
          if (remainingSeconds == 300) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('5 મિનિટ બાકી છે!'),
                backgroundColor: Colors.orange,
              ),
            );
          }
        }
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Question get currentQuestion => activeQuestions[currentIndex];

  String get formattedTime {
    final hours = remainingSeconds ~/ 3600;
    final minutes = (remainingSeconds % 3600) ~/ 60;
    final seconds = remainingSeconds % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:'
          '${minutes.toString().padLeft(2, '0')}:'
          '${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void selectAnswer(int index) {
    if (showInstantAnswer && widget.config.instantResult) return;

    setState(() {
      final question = currentQuestion;
      if (question.isMSQ) {
        if (selectedMSQAnswers[currentIndex].contains(index)) {
          selectedMSQAnswers[currentIndex].remove(index);
        } else {
          selectedMSQAnswers[currentIndex].add(index);
        }
      } else {
        selectedAnswers[currentIndex] = index;
      }

      bool hasAnswer = question.isMSQ
          ? selectedMSQAnswers[currentIndex].isNotEmpty
          : selectedAnswers[currentIndex] != null;

      if (statuses[currentIndex] == QuestionStatus.markedForReview ||
          statuses[currentIndex] == QuestionStatus.answeredAndMarked) {
        statuses[currentIndex] = hasAnswer
            ? QuestionStatus.answeredAndMarked
            : QuestionStatus.markedForReview;
      } else {
        statuses[currentIndex] = hasAnswer
            ? QuestionStatus.answered
            : QuestionStatus.unanswered;
      }

      if (widget.config.instantResult && !question.isMSQ) {
        _checkCurrentAnswerInstant();
      }
    });

    _autoSaveSession();
  }

  void checkAnswer() {
    setState(() {
      _checkCurrentAnswerInstant();
    });
  }

  void _checkCurrentAnswerInstant() {
    showInstantAnswer = true;
    final question = currentQuestion;
    final isCorrect = AnswerChecker.isCorrect(
      isMSQ: question.isMSQ,
      selectedAnswer: selectedAnswers[currentIndex],
      selectedAnswers: selectedMSQAnswers[currentIndex],
      correctAnswer: question.correctAnswer,
      correctAnswers: question.correctAnswers,
    );

    if (isCorrect) {
      statuses[currentIndex] = QuestionStatus.correct;
    } else {
      statuses[currentIndex] = QuestionStatus.incorrect;
      _recordMistake(
        question,
        userWrongAnswer: selectedAnswers[currentIndex],
        userWrongAnswers: selectedMSQAnswers[currentIndex],
      );
    }
  }

  Future<void> _recordMistake(
    Question question, {
    int? userWrongAnswer,
    List<int>? userWrongAnswers,
  }) async {
    if (recordedMistakeQuestionIds.contains(question.id)) return;
    recordedMistakeQuestionIds.add(question.id);

    topicMistakesMap[question.subTopic] = (topicMistakesMap[question.subTopic] ?? 0) + 1;
    await LocalStorageService.saveTopicMistakes(topicMistakesMap);

    await MistakeService.addOrUpdateMistake(
      Mistake(
        questionId: question.id,
        subject: question.subject,
        subTopic: question.subTopic,
        question: question.question,
        gujaratiQuestion: question.gujaratiQuestion,
        options: question.options,
        correctAnswer: question.correctAnswer,
        correctAnswers: question.correctAnswers,
        isMSQ: question.isMSQ,
        explanation: question.explanation,
        userWrongAnswer: userWrongAnswer,
        userWrongAnswers: userWrongAnswers ?? const [],
        lastWrongDate: DateTime.now().toIso8601String(),
      ),
    );
  }

  void toggleMarkForReview() {
    setState(() {
      final question = currentQuestion;
      bool hasAnswer = question.isMSQ
          ? selectedMSQAnswers[currentIndex].isNotEmpty
          : selectedAnswers[currentIndex] != null;

      if (statuses[currentIndex] == QuestionStatus.markedForReview) {
        statuses[currentIndex] = hasAnswer ? QuestionStatus.answered : QuestionStatus.unanswered;
      } else if (statuses[currentIndex] == QuestionStatus.answeredAndMarked) {
        statuses[currentIndex] = QuestionStatus.answered;
      } else {
        statuses[currentIndex] = hasAnswer ? QuestionStatus.answeredAndMarked : QuestionStatus.markedForReview;
      }
    });
    _autoSaveSession();
  }

  void _updateQuestionIndex(int newIndex) {
    _recordCurrentQuestionTime();
    setState(() {
      currentIndex = newIndex;
      final q = activeQuestions[currentIndex];
      bool isAnswered = q.isMSQ
          ? selectedMSQAnswers[currentIndex].isNotEmpty
          : selectedAnswers[currentIndex] != null;

      showInstantAnswer = widget.config.instantResult && isAnswered;
    });
    _autoSaveSession();
  }

  void nextQuestion() {
    if (currentIndex < activeQuestions.length - 1) {
      _updateQuestionIndex(currentIndex + 1);
    }
  }

  void previousQuestion() {
    if (currentIndex > 0) {
      _updateQuestionIndex(currentIndex - 1);
    }
  }

  int get correctCount {
    int count = 0;
    for (int i = 0; i < activeQuestions.length; i++) {
      final question = activeQuestions[i];
      if (AnswerChecker.isCorrect(
        isMSQ: question.isMSQ,
        selectedAnswer: selectedAnswers[i],
        selectedAnswers: selectedMSQAnswers[i],
        correctAnswer: question.correctAnswer,
        correctAnswers: question.correctAnswers,
      )) {
        count++;
      }
    }
    return count;
  }

  int get wrongCount {
    int count = 0;
    for (int i = 0; i < activeQuestions.length; i++) {
      final question = activeQuestions[i];

      bool isAnswered = question.isMSQ
          ? selectedMSQAnswers[i].isNotEmpty
          : selectedAnswers[i] != null;

      if (isAnswered && !AnswerChecker.isCorrect(
        isMSQ: question.isMSQ,
        selectedAnswer: selectedAnswers[i],
        selectedAnswers: selectedMSQAnswers[i],
        correctAnswer: question.correctAnswer,
        correctAnswers: question.correctAnswers,
      )) {
        count++;
      }
    }
    return count;
  }

  int get unansweredCount {
    int count = 0;
    for (int i = 0; i < activeQuestions.length; i++) {
      final question = activeQuestions[i];
      bool isAnswered = question.isMSQ
          ? selectedMSQAnswers[i].isNotEmpty
          : selectedAnswers[i] != null;
      if (!isAnswered) count++;
    }
    return count;
  }

  ScoreResult get calculatedResult {
    return ScoreCalculator.calculate(
      totalQuestions: activeQuestions.length,
      correct: correctCount,
      wrong: wrongCount,
      unattempted: unansweredCount,
      applyNegativeMarking: widget.config.negativeMarking,
    );
  }

  double get score => calculatedResult.finalScore;

  Future<bool> _handleExitAttempt() async {
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('ટેસ્ટમાંથી બહાર નીકળો?'),
        content: const Text(
          'તમે શું કરવા માંગો છો?\n\n'
          '• Pause & Save: પછીથી અહીંથી જ ચાલુ રાખો.\n'
          '• Discard & Cancel: ટેસ્ટ કેન્સલ થશે અને સ્કોર ગણાશે નહીં.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, 'continue'),
            child: const Text('ચાલુ રાખો'),
          ),
          ElevatedButton(
            onPressed: () async {
              await _autoSaveSession();
              if (dialogContext.mounted) {
                Navigator.pop(dialogContext, 'pause');
              }
            },
            child: const Text('Pause & Save'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () async {
              await LocalStorageService.clearTestSession(
                widget.config.mode == PracticeMode.mockTest ? 'mockTest' : 'practice',
              );
              if (dialogContext.mounted) {
                Navigator.pop(dialogContext, 'cancel');
              }
            },
            child: const Text('Discard / Cancel'),
          ),
        ],
      ),
    );

    if (result == 'pause' || result == 'cancel') {
      return true;
    }
    return false;
  }

  void submitExam({bool autoSubmit = false}) async {
    if (isSubmitting) return;

    setState(() {
      isSubmitting = true;
    });

    _timer?.cancel();

    if (autoSubmit) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('સમય પૂરો થયો! ઓટો સબમિટ થઈ રહ્યું છે...')),
      );
    }

    for (int i = 0; i < activeQuestions.length; i++) {
      final question = activeQuestions[i];
      bool isAnswered = question.isMSQ
          ? selectedMSQAnswers[i].isNotEmpty
          : selectedAnswers[i] != null;

      if (isAnswered) {
        final isCorrect = AnswerChecker.isCorrect(
          isMSQ: question.isMSQ,
          selectedAnswer: selectedAnswers[i],
          selectedAnswers: selectedMSQAnswers[i],
          correctAnswer: question.correctAnswer,
          correctAnswers: question.correctAnswers,
        );

        if (!isCorrect) {
          await _recordMistake(
            question,
            userWrongAnswer: selectedAnswers[i],
            userWrongAnswers: selectedMSQAnswers[i],
          );
        }
      }
    }

    final scoreRes = calculatedResult;
    final finalCorrect = scoreRes.correct;
    final finalWrong = scoreRes.wrong;
    final finalSkipped = scoreRes.unattempted;
    final finalScore = scoreRes.finalScore;
    final finalPercentage = scoreRes.netPercentage;
    final finalAccuracy = scoreRes.accuracy;

    _recordCurrentQuestionTime();

    final totalElapsed = DateTime.now().difference(_testStartTime).inSeconds;
    final sumSpent = questionTimeSpentSeconds.fold(0, (s, e) => s + e);
    if (sumSpent < math.max(1, totalElapsed)) {
      final actualTime = math.max(1, totalElapsed);
      if (activeQuestions.isNotEmpty) {
        final perQ = math.max(1, actualTime ~/ activeQuestions.length);
        for (int i = 0; i < questionTimeSpentSeconds.length; i++) {
          if (questionTimeSpentSeconds[i] == 0) {
            questionTimeSpentSeconds[i] = perQ;
          }
        }
      }
    }

    final examHistory = ExamHistory(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      subject: widget.subject,
      subTopic: widget.subTopic ?? 'Practice',
      date: DateTime.now().toIso8601String(),
      totalQuestions: activeQuestions.length,
      correct: finalCorrect,
      wrong: finalWrong,
      skipped: finalSkipped,
      score: finalScore,
      percentage: finalPercentage,
      accuracy: finalAccuracy,
      isPracticeRetry: widget.isPracticeRetry,
      questions: activeQuestions,
      selectedAnswers: List.from(selectedAnswers),
      selectedMSQAnswers: selectedMSQAnswers.map((l) => List<int>.from(l)).toList(),
      questionTimeSpent: List.from(questionTimeSpentSeconds),
    );

    await LocalStorageService.addExamToHistory(examHistory);
    await LocalStorageService.clearTestSession(
      widget.config.mode == PracticeMode.mockTest ? 'mockTest' : 'practice',
    );

    final examResult = ExamResult(
      subject: widget.subject,
      subTopic: widget.subTopic ?? 'Practice',
      totalQuestions: activeQuestions.length,
      correct: finalCorrect,
      wrong: finalWrong,
      skipped: finalSkipped,
      score: finalScore,
      percentage: finalPercentage,
      accuracy: finalAccuracy,
      questions: activeQuestions,
      selectedAnswers: List.from(selectedAnswers),
      selectedMSQAnswers: selectedMSQAnswers.map((l) => List<int>.from(l)).toList(),
      questionTimeSpent: questionTimeSpentSeconds,
    );

    try {
      await CompetitionService.recordTestResult(examResult);
    } catch (e) {
      debugPrint('Error recording competition result: $e');
    }

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => ResultScreen(result: examResult),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (activeQuestions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.subject)),
        body: const Center(child: Text('પ્રશ્નો ઉપલબ્ધ નથી')),
      );
    }

    final question = currentQuestion;
    bool isAnswered = question.isMSQ
        ? selectedMSQAnswers[currentIndex].isNotEmpty
        : selectedAnswers[currentIndex] != null;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await _handleExitAttempt();
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        key: _scaffoldKey,
        appBar: AppBar(
          title: Text(widget.subject),
          actions: [
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              tooltip: 'પ્રશ્ન ડીલીટ કરો (Delete MCQ)',
              onPressed: _confirmDeleteCurrentQuestion,
            ),
            IconButton(
              icon: const Icon(Icons.grid_view_rounded, color: Colors.blueAccent),
              tooltip: 'Question Palette Grid (પ્રશ્નો વિહંગાવલોકન)',
              onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
            ),
            IconButton(
              icon: const Icon(Icons.close_rounded, color: Colors.redAccent),
              tooltip: 'Cancel / Pause Test',
              onPressed: () async {
                final shouldPop = await _handleExitAttempt();
                if (shouldPop && context.mounted) {
                  Navigator.of(context).pop();
                }
              },
            ),
            IconButton(
              icon: const Icon(Icons.report_problem_outlined, color: Colors.orange),
              tooltip: 'Report MCQ',
              onPressed: () => _openReportQuestionScreen(currentQuestion),
            ),
            if (widget.config.timerEnabled)
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Row(
                    children: [
                      const Icon(Icons.timer_outlined, size: 18, color: Colors.redAccent),
                      const SizedBox(width: 4),
                      Text(
                        formattedTime,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.redAccent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        endDrawer: _buildPaletteDrawer(),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          InkWell(
                            onTap: () => _scaffoldKey.currentState?.openEndDrawer(),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.blue.shade200),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.grid_view_rounded, size: 16, color: Colors.blue),
                                  const SizedBox(width: 6),
                                  Text(
                                    'પ્રશ્ન ${currentIndex + 1} / ${activeQuestions.length}',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.blue),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (widget.config.timerEnabled && DateTime.now().difference(_questionStartTime).inSeconds > 60) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.orange.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.orange.shade300),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.speed_rounded, size: 14, color: Colors.orange),
                                  SizedBox(width: 4),
                                  Text('Speed Check (>60s)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.orange)),
                                ],
                              ),
                            ),
                          ],
                          if (question.isMSQ && widget.config.instantResult && isAnswered && !showInstantAnswer) ...[
                            const SizedBox(width: 8),
                            TextButton.icon(
                              onPressed: checkAnswer,
                              icon: const Icon(Icons.check_circle_outline),
                              label: const Text('જવાબ ચકાસો'),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: (currentIndex + 1) / activeQuestions.length,
                      backgroundColor: Colors.blue.shade50,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (question.isPYQ && question.examSource != null && question.examSource!.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.amber.shade100,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.amber.shade400),
                          ),
                          child: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 6,
                            children: [
                              Icon(Icons.verified, size: 15, color: Colors.amber.shade900),
                              Text(
                                '🏛️ ${question.examSource}',
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.amber.shade900),
                              ),
                            ],
                          ),
                        ),
                      if (question.gujaratiQuestion.isNotEmpty) ...[
                        MathText(
                          question.gujaratiQuestion,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: Colors.blueAccent,
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      MathText(
                        question.question,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 20),
                      ...List.generate(question.options.length, (index) {
                        final isDark = Theme.of(context).brightness == Brightness.dark;
                        final isSelected = question.isMSQ
                            ? selectedMSQAnswers[currentIndex].contains(index)
                            : selectedAnswers[currentIndex] == index;

                        final isCorrect = question.isMSQ
                            ? question.correctAnswers.contains(index)
                            : question.correctAnswer == index;

                        Color? cardColor;
                        Border borderSide = Border.all(color: Colors.transparent);
                        Widget? trailing;
                        Color optionTextColor = isDark ? Colors.white : Colors.black87;

                        if (showInstantAnswer) {
                          if (isCorrect) {
                            cardColor = isDark ? const Color(0xFF064E3B).withValues(alpha: 0.6) : Colors.green.shade50;
                            borderSide = Border.all(color: isDark ? Colors.greenAccent : Colors.green.shade600, width: 1.5);
                            optionTextColor = isDark ? Colors.greenAccent.shade100 : Colors.green.shade900;
                            trailing = Icon(Icons.check_circle_rounded, color: isDark ? Colors.greenAccent : Colors.green.shade700);
                          } else if (isSelected) {
                            cardColor = isDark ? const Color(0xFF4C0519).withValues(alpha: 0.6) : Colors.red.shade50;
                            borderSide = Border.all(color: isDark ? Colors.redAccent : Colors.red.shade600, width: 1.5);
                            optionTextColor = isDark ? Colors.redAccent.shade100 : Colors.red.shade900;
                            trailing = Icon(Icons.cancel_rounded, color: isDark ? Colors.redAccent : Colors.red.shade700);
                          }
                        } else if (isSelected) {
                          cardColor = isDark ? const Color(0xFF1E1B4B).withValues(alpha: 0.7) : Colors.indigo.shade50;
                          borderSide = Border.all(color: isDark ? Colors.indigoAccent : const Color(0xFF4F46E5), width: 1.8);
                          optionTextColor = isDark ? Colors.indigoAccent.shade100 : Colors.indigo.shade900;
                        }

                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOutCubic,
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: cardColor ?? (isDark ? const Color(0xFF1E293B) : Colors.white),
                            borderRadius: BorderRadius.circular(16),
                            border: isSelected || (showInstantAnswer && isCorrect)
                                ? borderSide
                                : Border.all(color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.grey.shade200, width: 1.0),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: const Color(0xFF4F46E5).withValues(alpha: 0.12),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                : [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.02),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: showInstantAnswer ? null : () => selectAnswer(index),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                child: Row(
                                  children: [
                                    AnimatedContainer(
                                      duration: const Duration(milliseconds: 200),
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? (showInstantAnswer
                                                ? (isCorrect ? const Color(0xFF10B981) : const Color(0xFFF43F5E))
                                                : const Color(0xFF4F46E5))
                                            : (showInstantAnswer && isCorrect
                                                ? const Color(0xFF10B981)
                                                : (isDark ? Colors.white.withValues(alpha: 0.08) : Colors.grey.shade100)),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(
                                        child: Text(
                                          String.fromCharCode(65 + index),
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: isSelected || (showInstantAnswer && isCorrect)
                                                ? Colors.white
                                                : (isDark ? Colors.white70 : Colors.grey.shade800),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: MathText(
                                        question.options[index],
                                        style: TextStyle(
                                          fontSize: 15,
                                          color: optionTextColor,
                                          fontWeight: isSelected || (showInstantAnswer && isCorrect)
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                        ),
                                      ),
                                    ),
                                    if (trailing != null) ...[
                                      const SizedBox(width: 8),
                                      trailing,
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }),

                      if (showInstantAnswer) ...[
                        const SizedBox(height: 8),
                        QuestionExplanationWidget(
                          question: question,
                          selectedAnswer: selectedAnswers[currentIndex],
                          selectedMSQAnswers: selectedMSQAnswers[currentIndex],
                          isAnswered: isAnswered,
                        ),
                        const SizedBox(height: 12),
                        _buildAiActionButtons(question),
                      ],
                    ],
                  ),
                ),
              ),
              _buildBottomBar(question),
            ],
          ),
        ),
      ),
    );
  }

  void _openReportQuestionScreen(Question question) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SuggestionReportScreen(
          initialCategory: 'Wrong MCQ / Answer',
          subject: question.subject.isNotEmpty ? question.subject : widget.subject,
          topic: widget.subTopic ?? question.subTopic,
          questionId: question.id,
          questionText: question.question,
          currentScreen: 'QuestionPracticeScreen',
        ),
      ),
    );
  }

  Widget _buildAiActionButtons(Question question) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isCorrect = AnswerChecker.isCorrect(
      isMSQ: question.isMSQ,
      selectedAnswer: selectedAnswers[currentIndex],
      selectedAnswers: selectedMSQAnswers[currentIndex],
      correctAnswer: question.correctAnswer,
      correctAnswers: question.correctAnswers,
    );

    final aiContext = AiContext(
      subject: question.subject,
      topic: widget.subTopic ?? question.subTopic,
      subtopic: question.subTopic,
      questionText: question.question,
      gujaratiQuestionText: question.gujaratiQuestion,
      options: question.options,
      correctAnswer: question.isMSQ ? question.correctAnswers : question.correctAnswer,
      userSelectedAnswer: question.isMSQ
          ? selectedMSQAnswers[currentIndex]
          : selectedAnswers[currentIndex],
      existingExplanation: question.explanation,
    );

    final chipBg = isDark ? const Color(0xFF1E293B) : Colors.blue.shade50;
    final textColor = isDark ? Colors.white : Colors.black87;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          ActionChip(
            avatar: const Icon(Icons.smart_toy, size: 16, color: Colors.blueAccent),
            label: Text('🤖 Ask AI', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: textColor)),
            backgroundColor: chipBg,
            onPressed: () {
              AiChatDialog.show(
                context,
                contextData: aiContext,
                initialAction: AiQuickAction.askAi,
              );
            },
          ),
          if (!isCorrect)
            ActionChip(
              avatar: const Icon(Icons.error_outline, size: 16, color: Colors.redAccent),
              label: const Text('🤖 Explain My Mistake', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.redAccent)),
              backgroundColor: isDark ? const Color(0xFF3B1219) : Colors.red.shade50,
              onPressed: () {
                AiChatDialog.show(
                  context,
                  contextData: aiContext,
                  initialAction: AiQuickAction.whyWrong,
                );
              },
            ),
          ActionChip(
            avatar: const Icon(Icons.help_outline, size: 16, color: Colors.indigoAccent),
            label: Text('Why other options wrong?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: textColor)),
            backgroundColor: chipBg,
            onPressed: () {
              AiChatDialog.show(
                context,
                contextData: aiContext,
                initialAction: AiQuickAction.otherOptions,
              );
            },
          ),
          ActionChip(
            avatar: const Icon(Icons.calculate_outlined, size: 16, color: Colors.tealAccent),
            label: Text('🧮 Solve with AI', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: textColor)),
            backgroundColor: chipBg,
            onPressed: () {
              AiChatDialog.show(
                context,
                contextData: aiContext,
                initialAction: AiQuickAction.solveStepByStep,
              );
            },
          ),
          ActionChip(
            avatar: const Icon(Icons.report_problem_outlined, size: 16, color: Colors.orangeAccent),
            label: const Text('🚩 Report MCQ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.orangeAccent)),
            backgroundColor: isDark ? const Color(0xFF382008) : Colors.orange.shade50,
            onPressed: () => _openReportQuestionScreen(question),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(Question question) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -5))],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            IconButton(
              onPressed: currentIndex > 0 ? previousQuestion : null,
              icon: const Icon(Icons.arrow_back_ios, size: 20),
              tooltip: 'અગાઉનો પ્રશ્ન',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            ),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: () => toggleBookmark(question),
                      icon: Icon(
                        bookmarkedIds.contains(question.id) ? Icons.bookmark : Icons.bookmark_border,
                        color: Colors.amber,
                        size: 22,
                      ),
                      tooltip: 'બુકમાર્ક કરો',
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                    ),
                    IconButton(
                      onPressed: () => _openReportQuestionScreen(question),
                      icon: const Icon(
                        Icons.report_problem_outlined,
                        color: Colors.orange,
                        size: 22,
                      ),
                      tooltip: 'રિપોર્ટ કરો (Report Question)',
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                    ),
                    IconButton(
                      onPressed: _confirmDeleteCurrentQuestion,
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.redAccent,
                        size: 22,
                      ),
                      tooltip: 'પ્રશ્ન ડીલીટ કરો (Delete MCQ)',
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                    ),
                    IconButton(
                      onPressed: toggleMarkForReview,
                      icon: Icon(
                        statuses[currentIndex] == QuestionStatus.markedForReview ||
                                statuses[currentIndex] == QuestionStatus.answeredAndMarked
                            ? Icons.flag
                            : Icons.flag_outlined,
                        color: Colors.purple,
                        size: 22,
                      ),
                      tooltip: 'રિવ્યુ માટે માર્ક કરો (Mark for Review)',
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                    ),
                  ],
                ),
              ),
            ),
            if (currentIndex == activeQuestions.length - 1)
              ElevatedButton(
                onPressed: submitExam,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('ટેસ્ટ પૂર્ણ કરો', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              )
            else
              ElevatedButton(
                onPressed: nextQuestion,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('આગળનો પ્રશ્ન', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaletteDrawer() {
    int answeredCount = 0;
    int reviewCount = 0;
    int correctCount = 0;
    int wrongCount = 0;
    int unansweredCount = 0;

    for (final s in statuses) {
      if (s == QuestionStatus.correct) correctCount++;
      if (s == QuestionStatus.incorrect) wrongCount++;
      if (s == QuestionStatus.answered || s == QuestionStatus.correct) answeredCount++;
      if (s == QuestionStatus.markedForReview || s == QuestionStatus.answeredAndMarked) reviewCount++;
      if (s == QuestionStatus.unanswered) unansweredCount++;
    }

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text('પ્રશ્નો વિહંગાવલોકન (Palette)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _buildLegendChip('સાચા', '$correctCount', Colors.green),
                  _buildLegendChip('ખોટા (Wrong)', '$wrongCount', Colors.red),
                  _buildLegendChip('રિવ્યુ (Review)', '$reviewCount', Colors.purple),
                  _buildLegendChip('જવાબ આપેલ', '$answeredCount', Colors.blue),
                  _buildLegendChip('બાકી', '$unansweredCount', Colors.grey),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Divider(),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                itemCount: activeQuestions.length,
                itemBuilder: (context, index) {
                  final status = statuses[index];
                  Color bgColor = Colors.grey.shade200;
                  Color textColor = Colors.black;

                  if (index == currentIndex) bgColor = Colors.blue.shade100;

                  switch (status) {
                    case QuestionStatus.correct:
                      bgColor = Colors.green.shade600;
                      textColor = Colors.white;
                      break;
                    case QuestionStatus.incorrect:
                      bgColor = Colors.red.shade600; // Red box for wrong answer
                      textColor = Colors.white;
                      break;
                    case QuestionStatus.answered:
                      bgColor = Colors.blue.shade600;
                      textColor = Colors.white;
                      break;
                    case QuestionStatus.markedForReview:
                      bgColor = Colors.purple.shade500;
                      textColor = Colors.white;
                      break;
                    case QuestionStatus.answeredAndMarked:
                      bgColor = Colors.deepPurple.shade700;
                      textColor = Colors.white;
                      break;
                    case QuestionStatus.unanswered:
                      bgColor = Colors.grey.shade200;
                      textColor = Colors.black87;
                      break;
                  }

                  return InkWell(
                    onTap: () {
                      _updateQuestionIndex(index);
                      Navigator.pop(context);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(8),
                        border: index == currentIndex ? Border.all(color: Colors.amber, width: 3) : null,
                      ),
                      alignment: Alignment.center,
                      child: Text('${index + 1}', style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        '$label: $value',
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color),
      ),
    );
  }
}
