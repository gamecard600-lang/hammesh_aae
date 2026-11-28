import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hammesh_aae/models/mistake.dart';
import 'package:hammesh_aae/models/exam_history.dart';
import 'package:hammesh_aae/models/question.dart';
import 'package:hammesh_aae/services/mistake_service.dart';
import 'package:hammesh_aae/services/analytics_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Weak Points and Repeated Mistakes Feature Tests', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await MistakeService.clearMistakes();
    });

    test('MistakeService increments wrongCount when same MCQ is answered wrong multiple times', () async {
      final mistake = Mistake(
        questionId: 5001,
        subject: 'Thermodynamics',
        subTopic: 'Zeroth Law & Temperature',
        question: 'What is Zeroth Law?',
        gujaratiQuestion: 'ઝીરોથ લો શું છે?',
        options: ['A', 'B', 'C', 'D'],
        correctAnswer: 0,
        correctAnswers: [0],
        isMSQ: false,
        explanation: 'Test exp',
      );

      // 1st wrong answer
      await MistakeService.addOrUpdateMistake(mistake);
      List<Mistake> list = await MistakeService.loadMistakes();
      expect(list.length, equals(1));
      expect(list.first.wrongCount, equals(1));

      // 2nd wrong answer on same question
      await MistakeService.addOrUpdateMistake(mistake);
      list = await MistakeService.loadMistakes();
      expect(list.length, equals(1));
      expect(list.first.wrongCount, equals(2));

      // 3rd wrong answer on same question
      await MistakeService.addOrUpdateMistake(mistake);
      list = await MistakeService.loadMistakes();
      expect(list.length, equals(1));
      expect(list.first.wrongCount, equals(3));

      final repeated = list.where((m) => m.wrongCount > 1).toList();
      expect(repeated.length, equals(1));
      expect(repeated.first.wrongCount, equals(3));
    });

    test('AnalyticsService identifies genuine weak topics based on accuracy < 60%', () {
      final mockHistory = [
        ExamHistory(
          id: '1',
          subject: 'Thermodynamics',
          subTopic: 'First Law - Energy & Enthalpy',
          date: DateTime.now().toIso8601String(),
          totalQuestions: 10,
          correct: 2,
          wrong: 8,
          skipped: 0,
          score: 0.0,
          percentage: 20.0,
          accuracy: 20.0,
          questions: List.generate(
            10,
            (i) => Question(
              id: 100 + i,
              subject: 'Thermodynamics',
              subTopic: 'First Law - Energy & Enthalpy',
              question: 'Q $i',
              gujaratiQuestion: 'પ્રશ્ન $i',
              options: ['A', 'B', 'C', 'D'],
              correctAnswer: 0,
              correctAnswers: [0],
              isMSQ: false,
              explanation: 'Exp',
            ),
          ),
          selectedAnswers: List.generate(10, (i) => i < 2 ? 0 : 1),
        ),
      ];

      final accuracies = AnalyticsService.calculateTopicAccuracies(mockHistory);
      expect(accuracies.length, equals(1));
      expect(accuracies.first.subTopic, equals('First Law - Energy & Enthalpy'));
      expect(accuracies.first.totalQuestionsAttempted, equals(10));
      expect(accuracies.first.accuracyPercentage, equals(20.0));
      expect(accuracies.first.isWeak, isTrue);
      expect(accuracies.first.insufficientData, isFalse);
    });
  });
}
