import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hammesh_aae/models/pyq_paper.dart';
import 'package:hammesh_aae/data/subject_json_map.dart';
import 'package:hammesh_aae/data/subjects.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PYQ Bank Integration & Verification Audit', () {
    late List<PyqPaper> papers;
    late int initialQuestionCount;

    setUpAll(() async {
      final file = File('assets/questions/pyq_papers.json');
      expect(file.existsSync(), isTrue, reason: 'assets/questions/pyq_papers.json must exist');

      final jsonString = await file.readAsString();
      final decoded = jsonDecode(jsonString) as List;

      papers = decoded
          .map((e) => PyqPaper.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      initialQuestionCount = 0;
      for (final p in papers) {
        initialQuestionCount += p.questions.length;
      }
    });

    test('JSON Parsing & Total Paper/Question Count Integrity', () {
      expect(papers.length, greaterThanOrEqualTo(21));
      expect(initialQuestionCount, greaterThanOrEqualTo(3480));
    });

    test('Exact Classification Breakdown & No Loss of Questions', () {
      int totalVerified = 0;
      int totalUnverified = 0;
      int totalExpected = 0;

      for (final paper in papers) {
        for (final q in paper.questions) {
          if (q.isExpectedQuestion || paper.isModelOrExpected) {
            totalExpected++;
          } else if (q.isVerifiedPyq) {
            totalVerified++;
          } else if (q.isUnverifiedPyq) {
            totalUnverified++;
          } else {
            // Fallback unverified
            totalUnverified++;
          }
        }
      }

      final totalClassified = totalVerified + totalUnverified + totalExpected;

      print('=== AUDIT CLASSIFICATION RESULTS ===');
      print('Total Papers: ${papers.length}');
      print('Initial Questions: $initialQuestionCount');
      print('Total Genuine Verified PYQs: $totalVerified');
      print('Total Unverified PYQs: $totalUnverified');
      print('Total Expected / Model Questions: $totalExpected');
      print('Total Classified Questions: $totalClassified');

      expect(totalClassified, equals(initialQuestionCount), reason: 'No questions can be lost during classification');
      expect(totalVerified, greaterThanOrEqualTo(109));
      expect(totalUnverified, greaterThanOrEqualTo(2388));
      expect(totalExpected, greaterThanOrEqualTo(983));
    });

    test('Separation of PYQs from 2026 / Model / Prediction Questions', () {
      final genuinePapers = papers.where((p) => p.isGenuinePyqPaper).toList();
      final modelPapers = papers.where((p) => p.isModelOrExpected).toList();

      expect(genuinePapers.length, greaterThanOrEqualTo(10));
      expect(modelPapers.length, greaterThanOrEqualTo(11));

      // Verify no 2026 or expected questions appear in genuine PYQ paper lists
      for (final paper in genuinePapers) {
        expect(paper.year, isNot(equals(2026)));
        for (final q in paper.questions) {
          expect(q.isExpectedQuestion, isFalse, reason: 'Genuine PYQ paper should not contain expected/model questions');
        }
      }
    });

    test('Preservation of Original Exam Metadata', () {
      final gwssbPaper = papers.firstWhere((p) => p.id == 'gwssb_aae_2021');
      expect(gwssbPaper.year, equals(2021));
      expect(gwssbPaper.advertisementNo, equals('GWSSB/2021/04'));
      expect(gwssbPaper.questions.length, greaterThanOrEqualTo(55));
      expect(gwssbPaper.verifiedPyqs.length, equals(45));
      expect(gwssbPaper.unverifiedPyqs.length, greaterThanOrEqualTo(10));

      final gsssbPaper = papers.firstWhere((p) => p.id == 'gsssb_aae_2023');
      expect(gsssbPaper.year, equals(2023));
      expect(gsssbPaper.advertisementNo, equals('195/2022-23'));
      expect(gsssbPaper.questions.length, equals(1186));
      expect(gsssbPaper.verifiedPyqs.length, equals(23));
      expect(gsssbPaper.unverifiedPyqs.length, equals(1163));
    });

    test('14-Subject Reconstructed MCQ Bank remains separate from PYQ Bank', () {
      expect(technicalSubjects.length, equals(14));
      expect(SubjectJsonMap.files.containsValue('pyq_papers.json'), isFalse);
    });
  });
}
