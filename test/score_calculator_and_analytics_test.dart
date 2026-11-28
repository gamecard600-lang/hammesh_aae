import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hammesh_aae/models/exam_history.dart';
import 'package:hammesh_aae/models/question.dart';
import 'package:hammesh_aae/services/analytics_service.dart';
import 'package:hammesh_aae/services/score_calculator.dart';
import 'package:hammesh_aae/services/local_storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Part 8 Required Test Cases - Scoring & Analytics Service', () {
    test('Test Case A: 37 questions, 27 correct, 10 wrong, 0 unattempted', () {
      final result = ScoreCalculator.calculate(
        totalQuestions: 37,
        correct: 27,
        wrong: 10,
        unattempted: 0,
        positiveMarksPerQuestion: 1.0,
        negativeMarkValue: 0.25,
        applyNegativeMarking: true,
        targetCutoffPercentage: 71.0,
      );

      expect(result.isValid, isTrue);
      expect(result.positiveMarks, equals(27.0));
      expect(result.negativeMarks, equals(2.50));
      expect(result.finalScore, equals(24.50));
      expect(result.maxMarks, equals(37.0));
      expect(double.parse(result.netPercentage.toStringAsFixed(2)), equals(66.22));
      expect(result.isCutoffPassed, isFalse);
      expect(result.grade, equals('B'));
    });

    test('Test Case B: 40 questions, 30 correct, 5 wrong, 5 unattempted', () {
      final result = ScoreCalculator.calculate(
        totalQuestions: 40,
        correct: 30,
        wrong: 5,
        unattempted: 5,
        positiveMarksPerQuestion: 1.0,
        negativeMarkValue: 0.25,
        applyNegativeMarking: true,
        targetCutoffPercentage: 71.0,
      );

      expect(result.isValid, isTrue);
      expect(result.positiveMarks, equals(30.0));
      expect(result.negativeMarks, equals(1.25));
      expect(result.finalScore, equals(28.75));
      expect(result.maxMarks, equals(40.0));
      expect(result.netPercentage, equals(71.875));
      expect(result.isCutoffPassed, isTrue);
      expect(result.grade, equals('B'));
    });

    test('Test Case C: 50 questions, 25 correct, 20 wrong, 5 unattempted', () {
      final result = ScoreCalculator.calculate(
        totalQuestions: 50,
        correct: 25,
        wrong: 20,
        unattempted: 5,
        positiveMarksPerQuestion: 1.0,
        negativeMarkValue: 0.25,
        applyNegativeMarking: true,
        targetCutoffPercentage: 71.0,
      );

      expect(result.isValid, isTrue);
      expect(result.positiveMarks, equals(25.0));
      expect(result.negativeMarks, equals(5.0));
      expect(result.finalScore, equals(20.0));
      expect(result.maxMarks, equals(50.0));
      expect(result.netPercentage, equals(40.0));
      expect(result.isCutoffPassed, isFalse);
      expect(result.grade, equals('C'));
    });

    test('Test Case D: Multiple tests containing questions from the same topic aggregate attempts correctly', () {
      final q1 = Question(
        id: 101,
        subject: 'Thermodynamics',
        subTopic: 'Laws of Thermodynamics',
        question: 'First Law of Thermodynamics is based on?',
        gujaratiQuestion: 'થર્મોડાયનેમિક્સનો પ્રથમ નિયમ શાના પર આધારિત છે?',
        options: ['Conservation of Energy', 'Conservation of Mass', 'Entropy', 'Momentum'],
        correctAnswer: 0,
        correctAnswers: [0],
        isMSQ: false,
        explanation: 'Energy conservation',
      );

      final q2 = Question(
        id: 102,
        subject: 'Thermodynamics',
        subTopic: 'Laws of Thermodynamics',
        question: 'Second Law introduces which property?',
        gujaratiQuestion: 'બીજો નિયમ કયો ગુણધર્મ રજૂ કરે છે?',
        options: ['Entropy', 'Enthalpy', 'Temperature', 'Pressure'],
        correctAnswer: 0,
        correctAnswers: [0],
        isMSQ: false,
        explanation: 'Entropy',
      );

      // Test 1: 2 attempts on Laws of Thermodynamics (1 correct, 1 wrong)
      final history1 = ExamHistory(
        id: 'test_101',
        subject: 'Thermodynamics',
        subTopic: 'Laws of Thermodynamics',
        date: '2026-03-01T10:00:00Z',
        totalQuestions: 2,
        correct: 1,
        wrong: 1,
        skipped: 0,
        score: 0.75,
        percentage: 37.5,
        accuracy: 50.0,
        questions: [q1, q2],
        selectedAnswers: [0, 1], // q1 correct (0), q2 wrong (1)
        selectedMSQAnswers: [[], []],
      );

      // Test 2: 3 attempts on Laws of Thermodynamics (2 correct, 1 wrong)
      final history2 = ExamHistory(
        id: 'test_102',
        subject: 'Thermodynamics',
        subTopic: 'Laws of Thermodynamics',
        date: '2026-03-02T10:00:00Z',
        totalQuestions: 3,
        correct: 2,
        wrong: 1,
        skipped: 0,
        score: 1.75,
        percentage: 58.33,
        accuracy: 66.67,
        questions: [q1, q2, q1],
        selectedAnswers: [0, 0, 1], // q1 correct, q2 correct, q1 wrong
        selectedMSQAnswers: [[], [], []],
      );

      final topicAccuracies = AnalyticsService.calculateTopicAccuracies([history1, history2]);
      final topicData = topicAccuracies.firstWhere((t) => t.subTopic == 'Laws of Thermodynamics');

      expect(topicData.totalAttempts, equals(5));
      expect(topicData.correctCount, equals(3));
      expect(topicData.wrongCount, equals(2));
      expect(topicData.positiveMarks, equals(3.0));
      expect(topicData.negativeMarks, equals(0.50));
      expect(topicData.netMarks, equals(2.50));
      expect(topicData.netPercentage, equals(50.0));
      expect(topicData.accuracyPercentage, equals(60.0));
      expect(topicData.insufficientData, isFalse);
      expect(topicData.isWeak, isTrue); // Net % 50% < 60%
    });

    test('Test Case E: A topic with 4 attempts returns Insufficient Data', () {
      final q1 = Question(
        id: 201,
        subject: 'Fluid Mechanics',
        subTopic: 'Bernoulli Equation',
        question: 'Bernoulli equation assumes?',
        gujaratiQuestion: 'બર્નોલી સમીકરણ શું ધારણા કરે છે?',
        options: ['Incompressible flow', 'Viscous flow', 'Unsteady flow', 'Rotational flow'],
        correctAnswer: 0,
        correctAnswers: [0],
        isMSQ: false,
        explanation: 'Incompressible ideal fluid',
      );

      final history = ExamHistory(
        id: 'test_fm_1',
        subject: 'Fluid Mechanics',
        subTopic: 'Bernoulli Equation',
        date: '2026-03-01T10:00:00Z',
        totalQuestions: 4,
        correct: 2,
        wrong: 2,
        skipped: 0,
        score: 1.5,
        percentage: 37.5,
        accuracy: 50.0,
        questions: [q1, q1, q1, q1],
        selectedAnswers: [0, 0, 1, 1],
        selectedMSQAnswers: [[], [], [], []],
      );

      final topicAccuracies = AnalyticsService.calculateTopicAccuracies([history]);
      final topicData = topicAccuracies.firstWhere((t) => t.subTopic == 'Bernoulli Equation');

      expect(topicData.totalAttempts, equals(4));
      expect(topicData.insufficientData, isTrue);
      expect(topicData.isWeak, isFalse); // Insufficient data topics must not be flagged as genuine weak topics
    });

    test('Test Case F: A topic with 5 attempts is Eligible for analytics', () {
      final q1 = Question(
        id: 202,
        subject: 'Fluid Mechanics',
        subTopic: 'Bernoulli Equation',
        question: 'Bernoulli equation is derived from?',
        gujaratiQuestion: 'બર્નોલી સમીકરણ શામાંથી મેળવવામાં આવે છે?',
        options: ['Euler equation', 'Navier-Stokes equation', 'Continuity equation', 'Laplace equation'],
        correctAnswer: 0,
        correctAnswers: [0],
        isMSQ: false,
        explanation: 'Integrated along a streamline of Euler equation',
      );

      final history = ExamHistory(
        id: 'test_fm_2',
        subject: 'Fluid Mechanics',
        subTopic: 'Bernoulli Equation',
        date: '2026-03-01T10:00:00Z',
        totalQuestions: 5,
        correct: 2,
        wrong: 3,
        skipped: 0,
        score: 1.25,
        percentage: 25.0,
        accuracy: 40.0,
        questions: [q1, q1, q1, q1, q1],
        selectedAnswers: [0, 0, 1, 1, 1],
        selectedMSQAnswers: [[], [], [], [], []],
      );

      final topicAccuracies = AnalyticsService.calculateTopicAccuracies([history]);
      final topicData = topicAccuracies.firstWhere((t) => t.subTopic == 'Bernoulli Equation');

      expect(topicData.totalAttempts, equals(5));
      expect(topicData.insufficientData, isFalse);
      expect(topicData.isWeak, isTrue); // 25% < 60%
    });

    test('Test Case G: Historical records remain accessible and unchanged after update', () async {
      SharedPreferences.setMockInitialValues({
        'exam_history_v2': '[{"id":"h1","subject":"SOM","subTopic":"Stress Strain","date":"2026-01-01","totalQuestions":10,"correct":8,"wrong":2,"skipped":0,"score":7.5,"percentage":75.0,"accuracy":80.0,"isPracticeRetry":false,"questions":[],"selectedAnswers":[],"selectedMSQAnswers":[],"questionTimeSpent":[]}]',
      });

      final loadedHistory = await LocalStorageService.loadExamHistory();
      expect(loadedHistory.length, equals(1));
      expect(loadedHistory.first.id, equals('h1'));
      expect(loadedHistory.first.subject, equals('SOM'));
      expect(loadedHistory.first.score, equals(7.5));
      expect(loadedHistory.first.percentage, equals(75.0));

      // Test adding a new record preserves previous records
      final newExam = ExamHistory(
        id: 'h2',
        subject: 'RAC',
        subTopic: 'Psychrometry',
        date: '2026-03-05',
        totalQuestions: 20,
        correct: 15,
        wrong: 5,
        skipped: 0,
        score: 13.75,
        percentage: 68.75,
        accuracy: 75.0,
      );

      await LocalStorageService.addExamToHistory(newExam);
      final updatedHistory = await LocalStorageService.loadExamHistory();

      expect(updatedHistory.length, equals(2));
      expect(updatedHistory.any((h) => h.id == 'h1'), isTrue);
      expect(updatedHistory.any((h) => h.id == 'h2'), isTrue);
    });
  });
}
