import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hammesh_aae/services/current_affairs_service.dart';
import 'package:hammesh_aae/services/question_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (MethodCall methodCall) async {
        return '.';
      },
    );
  });

  group('Current Affairs Topic Mapping & Question Engine Verification', () {
    test('1. Verify CurrentAffairsService loads all 180 questions', () async {
      CurrentAffairsService.clearCache();
      final questions = await CurrentAffairsService.loadAllQuestions();
      expect(questions.length, equals(180));

      final subtopics = questions.map((q) => q.subTopic).toSet();
      expect(subtopics.length, equals(10));
      for (final st in subtopics) {
        expect(st.isNotEmpty, isTrue);
      }
    });

    test('2. Verify QuestionService loads Current Affairs questions for both English & Gujarati subject names', () async {
      QuestionService.clearCache();
      CurrentAffairsService.clearCache();
      final engQuestions = await QuestionService.loadQuestionsBySubject('Current Affairs');
      expect(engQuestions.length, equals(180));

      QuestionService.clearCache();
      CurrentAffairsService.clearCache();
      final gujQuestions = await QuestionService.loadQuestionsBySubject('સામાન્ય વર્તમાન પ્રવાહો');
      expect(gujQuestions.length, equals(180));
    });

    test('3. Verify Month-wise filtering across all 6 months', () async {
      CurrentAffairsService.clearCache();
      final months = ['June 2026', 'July 2026', 'August 2026', 'September 2026', 'October 2026', 'November 2026'];
      for (final m in months) {
        final mQuestions = await CurrentAffairsService.loadQuestionsByMonth(m);
        expect(mQuestions.length, equals(30), reason: 'Month $m should have exactly 30 MCQs');
      }
    });

    test('4. Verify Category-wise filtering across all 10 categories', () async {
      CurrentAffairsService.clearCache();
      for (final cat in CurrentAffairsService.availableCategories) {
        final cQuestions = await CurrentAffairsService.loadQuestionsByCategory(cat);
        expect(cQuestions.length, greaterThan(0), reason: 'Category $cat should have questions');
      }
    });
  });
}
