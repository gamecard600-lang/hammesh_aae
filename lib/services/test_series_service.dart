import 'dart:math';
import '../models/question.dart';
import 'question_service.dart';

class SubjectWeightage {
  final String subjectName;
  final String jsonFile;
  final int officialMarks; // Part-B official 120 marks breakdown
  final int scaledMarks; // 50% weightage = 60 marks total

  const SubjectWeightage({
    required this.subjectName,
    required this.jsonFile,
    required this.officialMarks,
    required this.scaledMarks,
  });
}

class TestSeriesService {
  // Official GSSSB Advt 419/2026-27 Part-B breakdown (120 marks -> 60 marks)
  static const List<SubjectWeightage> partBWeightage = [
    SubjectWeightage(subjectName: 'Thermodynamics', jsonFile: 'thermodynamics.json', officialMarks: 10, scaledMarks: 5),
    SubjectWeightage(subjectName: 'Fluid Mechanics', jsonFile: 'fluid_mechanics.json', officialMarks: 12, scaledMarks: 6),
    SubjectWeightage(subjectName: 'Power Engineering', jsonFile: 'power_engineering.json', officialMarks: 8, scaledMarks: 4),
    SubjectWeightage(subjectName: 'I.C. Engines', jsonFile: 'ic_engines.json', officialMarks: 12, scaledMarks: 6),
    SubjectWeightage(subjectName: 'Refrigeration & Air Conditioning', jsonFile: 'refrigeration_air_conditioning.json', officialMarks: 8, scaledMarks: 4),
    SubjectWeightage(subjectName: 'Engineering Mechanics', jsonFile: 'engineering_mechanics.json', officialMarks: 8, scaledMarks: 4),
    SubjectWeightage(subjectName: 'Mechanics of Materials', jsonFile: 'mechanics_of_materials.json', officialMarks: 12, scaledMarks: 6),
    SubjectWeightage(subjectName: 'Kinematics & Theory of Machines', jsonFile: 'kinematics_theory_of_machines.json', officialMarks: 10, scaledMarks: 5),
    SubjectWeightage(subjectName: 'Engineering Materials', jsonFile: 'engineering_materials.json', officialMarks: 10, scaledMarks: 5),
    SubjectWeightage(subjectName: 'Manufacturing Processes', jsonFile: 'manufacturing_processes.json', officialMarks: 12, scaledMarks: 6),
    SubjectWeightage(subjectName: 'Metrology & Inspection', jsonFile: 'metrology_inspection.json', officialMarks: 6, scaledMarks: 3),
    SubjectWeightage(subjectName: 'Computer Integrated Manufacturing', jsonFile: 'computer_integrated_manufacturing.json', officialMarks: 4, scaledMarks: 2),
    SubjectWeightage(subjectName: 'Operations Research', jsonFile: 'operations_research.json', officialMarks: 4, scaledMarks: 2),
    SubjectWeightage(subjectName: 'Current Trends & Recent Advancements', jsonFile: 'current_trends_recent_advancements.json', officialMarks: 4, scaledMarks: 2),
  ];

  /// Generates exact 60-mark Part-B Technical Mock Test strictly following GSSSB Advt 419/2026-27 weightages
  static Future<List<Question>> generate60MarkPartBMockTest() async {
    final List<Question> mockQuestions = [];

    for (final weight in partBWeightage) {
      final subjectQuestions = await QuestionService.loadQuestionsBySubject(weight.subjectName);
      if (subjectQuestions.isEmpty) continue;

      final pool = List<Question>.from(subjectQuestions)..shuffle();
      final take = min(weight.scaledMarks, pool.length);
      mockQuestions.addAll(pool.take(take));
    }

    mockQuestions.shuffle();
    return mockQuestions;
  }

  /// Generates Subject-Wise Test (e.g. 20-30 questions for a specific technical subject)
  static Future<List<Question>> generateSubjectWiseTest(String subjectName, {int questionCount = 25}) async {
    final questions = await QuestionService.loadQuestionsBySubject(subjectName);
    final pool = List<Question>.from(questions)..shuffle();
    return pool.take(min(questionCount, pool.length)).toList();
  }

  /// Generates Topic-Wise Test for a specific subtopic
  static Future<List<Question>> generateTopicWiseTest(String subjectName, String subTopic) async {
    final allQuestions = await QuestionService.loadQuestionsBySubject(subjectName);
    final filtered = allQuestions.where((q) => q.subTopic.trim() == subTopic.trim()).toList();
    filtered.shuffle();
    return filtered;
  }

  /// Generates Mixed Technical Test across chosen subjects
  static Future<List<Question>> generateMixedTechnicalTest(List<String> subjectNames, {int totalQuestions = 50}) async {
    final List<Question> pool = [];
    for (final name in subjectNames) {
      final questions = await QuestionService.loadQuestionsBySubject(name);
      pool.addAll(questions);
    }
    pool.shuffle();
    return pool.take(min(totalQuestions, pool.length)).toList();
  }

  /// Generates PYQ-Based Test from genuine Previous Year Questions (excluding expected/model questions)
  static Future<List<Question>> generatePYQTest({String? subjectName, int limit = 50}) async {
    final List<Question> pyqPool = [];
    if (subjectName != null && subjectName.isNotEmpty) {
      final questions = await QuestionService.loadQuestionsBySubject(subjectName);
      pyqPool.addAll(questions.where((q) => q.isPYQ && !q.isExpectedQuestion));
    } else {
      for (final weight in partBWeightage) {
        final questions = await QuestionService.loadQuestionsBySubject(weight.subjectName);
        pyqPool.addAll(questions.where((q) => q.isPYQ && !q.isExpectedQuestion));
      }
    }
    pyqPool.shuffle();
    return pyqPool.take(min(limit, pyqPool.length)).toList();
  }

}
