import 'package:flutter_test/flutter_test.dart';
import 'package:hammesh_aae/models/exam_history.dart';
import 'package:hammesh_aae/services/analytics_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Retry Practice Exam Exclusion Tests', () {
    test('AnalyticsService.calculateTopicAccuracies ignores records with isPracticeRetry = true', () {
      final originalExam = ExamHistory(
        id: 'orig_1',
        subject: 'Thermodynamics',
        subTopic: 'Laws of Thermodynamics',
        date: '2025-01-01',
        totalQuestions: 10,
        correct: 7,
        wrong: 3,
        skipped: 0,
        score: 7.0,
        percentage: 70.0,
        accuracy: 70.0,
        isPracticeRetry: false,
      );

      final retryExam = ExamHistory(
        id: 'retry_1',
        subject: 'Thermodynamics',
        subTopic: 'Laws of Thermodynamics',
        date: '2025-01-01',
        totalQuestions: 3,
        correct: 3,
        wrong: 0,
        skipped: 0,
        score: 3.0,
        percentage: 100.0,
        accuracy: 100.0,
        isPracticeRetry: true,
      );

      final historyList = [originalExam, retryExam];

      final topicAccuracies = AnalyticsService.calculateTopicAccuracies(historyList);

      expect(topicAccuracies.length, equals(1));
      final topic = topicAccuracies.first;
      expect(topic.totalAttempts, equals(10));
      expect(topic.correctCount, equals(7));
      expect(topic.wrongCount, equals(3));
      expect(topic.accuracyPercentage, closeTo(70.0, 0.1));
    });
  });
}
