import '../models/exam_history.dart';
import '../models/question.dart';
import '../services/answer_checker.dart';
import '../data/subject_json_map.dart';

enum TopicPerformanceCategory {
  weak, // Net Percentage < 60%
  average, // 60% <= Net Percentage < 75%
  strong, // Net Percentage >= 75%
}

class TopicAccuracy {
  final String subject;
  final String subTopic;
  final int totalAttempts; // attempted questions = correct + wrong
  final int correctCount;
  final int wrongCount;
  final int unattemptedCount;
  final double positiveMarks;
  final double negativeMarks;
  final double netMarks;
  final double maxAttemptedMarks;
  final double accuracyPercentage;
  final double netPercentage;
  final TopicPerformanceCategory category;
  final bool insufficientData;

  TopicAccuracy({
    required this.subject,
    required this.subTopic,
    required this.totalAttempts,
    required this.correctCount,
    required this.wrongCount,
    required this.unattemptedCount,
    required this.positiveMarks,
    required this.negativeMarks,
    required this.netMarks,
    required this.maxAttemptedMarks,
    required this.accuracyPercentage,
    required this.netPercentage,
    required this.category,
    required this.insufficientData,
  });

  /// Backward-compatible getter for existing UI components
  int get totalQuestionsAttempted => totalAttempts;
  bool get isWeak => !insufficientData && category == TopicPerformanceCategory.weak;
}

class AnalyticsService {
  /// Minimum 5 attempts required in a topic before computing weakness (Phase 3.6 Rule)
  static const int minAttemptsRequired = 5;

  /// Calculates real topic-wise performance across all saved exam history
  static List<TopicAccuracy> calculateTopicAccuracies(List<ExamHistory> historyList) {
    final Map<String, _TopicCounter> tracker = {};
    final Set<String> processedHistoryIds = {};

    for (final history in historyList) {
      if (history.isPracticeRetry) continue;

      // Deduplicate history records
      final historyKey = history.id.isNotEmpty
          ? history.id
          : '${history.subject}_${history.date}_${history.score}_${history.totalQuestions}';
      if (processedHistoryIds.contains(historyKey)) continue;
      processedHistoryIds.add(historyKey);

      final List<Question> questions = history.questions;
      final List<int?> selectedAnswers = history.selectedAnswers;
      final List<List<int>> selectedMSQAnswers = history.selectedMSQAnswers;

      if (questions.isNotEmpty) {
        for (int i = 0; i < questions.length; i++) {
          final q = questions[i];
          String subject = q.subject.trim();
          String subTopic = q.subTopic.trim();

          if (subject.isEmpty || subject == 'Mock Test' || subject == 'Full Mock Test' || subject.startsWith('Part-B')) {
            subject = history.subject.trim();
          }
          if (subTopic.isEmpty || subTopic == 'Practice') {
            subTopic = history.subTopic.trim();
          }

          if (subject == 'Mock Test' || subject == 'Full Mock Test' || subject.startsWith('Part-B')) {
            subject = 'General';
          }
          if (subTopic == 'Practice' || subTopic.isEmpty) {
            subTopic = 'General';
          }

          subject = SubjectJsonMap.normalizeSubjectName(subject);

          final key = '$subject::$subTopic';
          tracker.putIfAbsent(key, () => _TopicCounter(subject: subject, subTopic: subTopic));

          final sel = i < selectedAnswers.length ? selectedAnswers[i] : null;
          final msqSel = i < selectedMSQAnswers.length ? selectedMSQAnswers[i] : <int>[];

          final isNotAnswered = q.isMSQ ? msqSel.isEmpty : sel == null;
          if (isNotAnswered) {
            tracker[key]!.unattempted++;
            continue; // Skip unattempted questions from attempt count
          }

          final isCorrect = AnswerChecker.isCorrect(
            isMSQ: q.isMSQ,
            selectedAnswer: sel,
            selectedAnswers: msqSel,
            correctAnswer: q.correctAnswer,
            correctAnswers: q.correctAnswers,
          );

          tracker[key]!.attempted++;
          if (isCorrect) {
            tracker[key]!.correct++;
          } else {
            tracker[key]!.wrong++;
          }
        }
      } else {
        // Fallback for summary exam history records without embedded questions list
        String subject = history.subject.trim();
        String subTopic = history.subTopic.trim();

        if (subject.isEmpty && subTopic.isEmpty) {
          subject = 'General';
          subTopic = 'Unmapped Topics';
        } else if (subTopic.isEmpty) {
          subTopic = 'General';
        } else if (subject.isEmpty) {
          subject = 'General';
        }

        final key = '$subject::$subTopic';
        tracker.putIfAbsent(key, () => _TopicCounter(subject: subject, subTopic: subTopic));

        tracker[key]!.attempted += (history.correct + history.wrong);
        tracker[key]!.correct += history.correct;
        tracker[key]!.wrong += history.wrong;
        tracker[key]!.unattempted += history.skipped;
      }
    }

    final List<TopicAccuracy> results = [];

    tracker.forEach((key, counter) {
      final totalAttempts = counter.attempted;
      final insufficient = totalAttempts < minAttemptsRequired;

      final double posMarks = counter.correct * 1.0;
      final double negMarks = counter.wrong * 0.25;
      final double netMarks = posMarks - negMarks;
      final double maxAttemptedMarks = totalAttempts * 1.0;

      final double accuracy = totalAttempts == 0 ? 0.0 : (counter.correct / totalAttempts) * 100.0;
      final double netPct = maxAttemptedMarks <= 0 ? 0.0 : (netMarks / maxAttemptedMarks) * 100.0;

      TopicPerformanceCategory cat = TopicPerformanceCategory.strong;
      if (netPct < 60.0) {
        cat = TopicPerformanceCategory.weak;
      } else if (netPct < 75.0) {
        cat = TopicPerformanceCategory.average;
      }

      results.add(TopicAccuracy(
        subject: counter.subject,
        subTopic: counter.subTopic,
        totalAttempts: totalAttempts,
        correctCount: counter.correct,
        wrongCount: counter.wrong,
        unattemptedCount: counter.unattempted,
        positiveMarks: posMarks,
        negativeMarks: negMarks,
        netMarks: netMarks,
        maxAttemptedMarks: maxAttemptedMarks,
        accuracyPercentage: accuracy,
        netPercentage: netPct,
        category: cat,
        insufficientData: insufficient,
      ));
    });

    // Sort weak topics first (lowest Net Percentage to highest)
    results.sort((a, b) => a.netPercentage.compareTo(b.netPercentage));

    return results;
  }

  /// Returns genuine weak topics with sufficient attempt history (>= 5 attempts)
  static List<TopicAccuracy> getWeakTopics(List<ExamHistory> historyList) {
    return calculateTopicAccuracies(historyList)
        .where((t) => !t.insufficientData && t.isWeak)
        .toList();
  }
}

class _TopicCounter {
  final String subject;
  final String subTopic;
  int attempted = 0;
  int correct = 0;
  int wrong = 0;
  int unattempted = 0;

  _TopicCounter({required this.subject, required this.subTopic});
}
