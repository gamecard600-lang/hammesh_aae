import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hammesh_aae/screens/result_screen.dart';
import 'package:hammesh_aae/screens/progress_screen.dart';
import 'package:hammesh_aae/screens/mistakes_screen.dart';
import 'package:hammesh_aae/screens/weak_points_screen.dart';
import 'package:hammesh_aae/screens/study_material/study_material_screen.dart';
import 'package:hammesh_aae/models/exam_result.dart';
import 'package:hammesh_aae/models/question.dart';
import 'package:hammesh_aae/models/study_material.dart';
import 'package:hammesh_aae/widgets/question_explanation_widget.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  group('Comprehensive Screen Overflow & Responsive Layout Audit', () {
    testWidgets('1. Render ResultScreen on small screen (320x480) without overflow', (tester) async {
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final dummyResult = ExamResult(
        subject: 'Thermodynamics & Power Systems Long Name',
        subTopic: 'Thermodynamic Systems & Control Volume Extra Long Name',
        totalQuestions: 10,
        correct: 7,
        wrong: 2,
        skipped: 1,
        score: 6.5,
        percentage: 65.0,
        accuracy: 77.7,
        questions: [
          Question(
            id: 1,
            subject: 'Thermodynamics',
            subTopic: 'Thermodynamic Systems',
            question: 'Sample question text with long detailed explanation testing layout overflow constraints.',
            gujaratiQuestion: 'નમૂના પ્રશ્ન લખાણ જે લેઆઉટ ઓવરફ્લો ચકાસણી કરે છે.',
            options: ['Option A long text', 'Option B long text', 'Option C', 'Option D'],
            correctAnswer: 0,
            correctAnswers: [0],
            isMSQ: false,
            explanation: 'Detailed explanation text in Gujarati for testing responsive text wrapping.',
          ),
        ],
        selectedAnswers: [0],
        selectedMSQAnswers: [[]],
        questionTimeSpent: [25],
      );

      await tester.pumpWidget(MaterialApp(
        home: ResultScreen(result: dummyResult),
      ));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull, reason: 'ResultScreen must render without overflow exception');
    });

    testWidgets('2. Render ProgressScreen on small screen without overflow', (tester) async {
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const MaterialApp(
        home: ProgressScreen(),
      ));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull, reason: 'ProgressScreen must render without overflow exception');
    });

    testWidgets('3. Render MistakesScreen and WeakPointsScreen without overflow', (tester) async {
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const MaterialApp(
        home: MistakesScreen(),
      ));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const MaterialApp(
        home: WeakPointsScreen(),
      ));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets('4. Render QuestionExplanationWidget without overflow', (tester) async {
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final dummyQ = Question(
        id: 101,
        subject: 'Fluid Mechanics & Turbomachinery',
        subTopic: 'Water Turbines, Heads, Efficiencies & Velocity Triangles',
        question: 'Calculate the hydraulic efficiency of a Kaplan turbine operating under 20 m head.',
        gujaratiQuestion: 'કેપ્લાન ટર્બાઇન માટે હાઇડ્રોલિક કાર્યક્ષમતાની ગણતરી કરો.',
        options: ['75.5%', '85.2%', '92.4%', '98.0%'],
        correctAnswer: 2,
        correctAnswers: [2],
        isMSQ: false,
        explanation: 'Hydraulic efficiency eta_h = (H - h_f) / H = (20 - 1.5) / 20 = 92.5%.',
        examSource: 'GSSSB AAE Mechanical 2023',
      );

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: QuestionExplanationWidget(
              question: dummyQ,
              selectedAnswer: 1,
              isAnswered: true,
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets('5. Render StudyMaterialScreen for Thermodynamics without overflow', (tester) async {
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final dummyMaterial = StudyMaterial(
        id: 1,
        title: 'First Law of Thermodynamics & Enthalpy',
        subject: 'Thermodynamics',
        topic: 'First Law - Energy & Enthalpy',
        overview: 'Overview text for testing responsiveness.',
        concept: 'Concept explanation text.',
        definitions: ['Def 1'],
        detailedTheory: 'Detailed theory content.',
        keyPoints: ['Point 1', 'Point 2'],
        formulas: ['dQ = dU + dW', 'h = u + Pv'],
        solvedExamples: ['Ex 1'],
        importantPoints: ['Imp 1'],
        examPoints: ['Exam 1'],
        commonMistakes: ['Mistake 1'],
        quickRevision: ['Rev 1'],
        mcqs: ['MCQ 1'],
        msqs: ['MSQ 1'],
      );

      await tester.pumpWidget(MaterialApp(
        home: StudyMaterialScreen(
          material: dummyMaterial,
        ),
      ));
      await tester.pump(const Duration(milliseconds: 200));

      expect(tester.takeException(), isNull);
    });
  });
}
