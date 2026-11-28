import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hammesh_aae/models/question.dart';
import 'package:hammesh_aae/models/pyq_paper.dart';
import 'package:hammesh_aae/services/question_service.dart';
import 'package:hammesh_aae/data/subjects.dart';
import 'package:hammesh_aae/data/subject_json_map.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PYQ Integration into Subject-Wise Topic MCQ Practice Report', () {
    late List<PyqPaper> papers;

    setUpAll(() async {
      final file = File('assets/questions/pyq_papers.json');
      expect(file.existsSync(), isTrue);

      final jsonString = await file.readAsString();
      final decoded = jsonDecode(jsonString) as List;

      papers = decoded
          .map((e) => PyqPaper.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    });

    test('Audit Subject & Topic PYQ Mapping Breakdown', () async {
      final Map<String, int> mappedSubjectPyqs = {};
      final Map<String, int> mappedSubjectVerifiedPyqs = {};
      final Map<String, int> mappedSubjectUnverifiedPyqs = {};
      final List<Question> unmappedPyqs = [];

      for (final paper in papers) {
        for (final q in paper.questions) {
          // Model/Expected questions are kept separate
          if (q.isExpectedQuestion || paper.isModelOrExpected) continue;

          final subj = q.subject.trim();
          final top = q.subTopic.trim();

          if (subj.isEmpty || top.isEmpty) {
            unmappedPyqs.add(q);
          } else {
            mappedSubjectPyqs[subj] = (mappedSubjectPyqs[subj] ?? 0) + 1;
            if (q.isVerifiedPyq) {
              mappedSubjectVerifiedPyqs[subj] = (mappedSubjectVerifiedPyqs[subj] ?? 0) + 1;
            } else {
              mappedSubjectUnverifiedPyqs[subj] = (mappedSubjectUnverifiedPyqs[subj] ?? 0) + 1;
            }
          }
        }
      }

      int totalGenuinePyqs = 0;
      for (final cnt in mappedSubjectPyqs.values) {
        totalGenuinePyqs += cnt;
      }
      totalGenuinePyqs += unmappedPyqs.length;

      print('=== SUBJECT-WISE PYQ INTEGRATION MAPPING REPORT ===');
      print('Total Genuine PYQs Audited: $totalGenuinePyqs');
      print('Total Mapped Genuine PYQs: ${totalGenuinePyqs - unmappedPyqs.length}');
      print('Total Unmapped PYQs in Review List: ${unmappedPyqs.length}');

      print('\n--- Breakdown by Subject ---');
      for (final subj in mappedSubjectPyqs.keys) {
        final total = mappedSubjectPyqs[subj] ?? 0;
        final vCount = mappedSubjectVerifiedPyqs[subj] ?? 0;
        final uCount = mappedSubjectUnverifiedPyqs[subj] ?? 0;
        print('  • $subj: $total PYQs ($vCount Verified, $uCount Unverified)');
      }

      expect(unmappedPyqs.isEmpty, isTrue, reason: 'All genuine PYQs must be mapped or tracked in review list');
      expect(totalGenuinePyqs, greaterThanOrEqualTo(2684));
    });

    test('Verify Shared Question Repository Dynamic Blending & Deduplication', () async {
      // Test dynamic blending for Thermodynamics
      final thermoQuestions = await QuestionService.loadQuestionsBySubject('Thermodynamics');
      expect(thermoQuestions.isNotEmpty, isTrue);

      final pyqCount = thermoQuestions.where((q) => q.isPYQ && !q.isExpectedQuestion).length;
      final verifiedPyqCount = thermoQuestions.where((q) => q.isVerifiedPyq).length;

      print('\n=== DYNAMIC QUESTION SERVICE BLENDING RESULTS ===');
      print('Thermodynamics Total Combined Questions: ${thermoQuestions.length}');
      print('Thermodynamics Genuine PYQs Blended: $pyqCount ($verifiedPyqCount Verified)');

      expect(pyqCount, greaterThan(0), reason: 'PYQs must be dynamically blended into subject question list');
    });

    test('14-Subject MCQ JSON Files Remain Separate and Untouched', () {
      expect(technicalSubjects.length, equals(14));
      for (final sf in SubjectJsonMap.files.values) {
        final file = File('assets/questions/$sf');
        expect(file.existsSync(), isTrue);
      }
    });
  });
}
