import 'package:flutter_test/flutter_test.dart';
import 'package:hammesh_aae/services/test_series_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Phase 2 - Exam-Based Test Series Engine Tests', () {
    test('60-Mark Part-B Technical Mock Test generation strictly matches official 50% weightage', () async {
      final questions = await TestSeriesService.generate60MarkPartBMockTest();
      expect(questions.length, equals(60), reason: 'Part-B mock test must have exactly 60 questions (50% of 120 marks)');

      final Map<String, int> subjectCounts = {};
      for (var q in questions) {
        subjectCounts[q.subject] = (subjectCounts[q.subject] ?? 0) + 1;
      }

      print('=== 60-MARK PART-B MOCK TEST GENERATED SUBJECT DISTRIBUTION ===');
      subjectCounts.forEach((subj, count) {
        print(' - $subj: $count questions');
      });

      // Verify exact total length and subject presence
      expect(questions.every((q) => q.subject.isNotEmpty), isTrue);
      expect(subjectCounts.keys.length, greaterThan(10));
    });

    test('Subject-Wise Test generation works properly', () async {
      final questions = await TestSeriesService.generateSubjectWiseTest('Thermodynamics', questionCount: 20);
      expect(questions.length, equals(20));
      expect(questions.isNotEmpty, isTrue);
    });

    test('Topic-Wise Test generation works properly', () async {
      final questions = await TestSeriesService.generateTopicWiseTest('Thermodynamics', 'Thermodynamic Systems & Control Volume');
      expect(questions.isNotEmpty, isTrue);
      expect(questions.every((q) => q.subTopic == 'Thermodynamic Systems & Control Volume'), isTrue);
    });

    test('PYQ Test generation returns questions with exam sources', () async {
      final pyqs = await TestSeriesService.generatePYQTest(limit: 20);
      print('Generated ${pyqs.length} PYQ test questions');
      expect(pyqs.length, greaterThan(0));
      expect(pyqs.every((q) => q.isPYQ), isTrue);
    });
  });
}
