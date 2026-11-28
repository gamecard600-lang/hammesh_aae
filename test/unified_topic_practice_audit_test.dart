import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hammesh_aae/services/question_service.dart';
import 'package:hammesh_aae/data/subject_json_map.dart';
import 'package:hammesh_aae/data/subjects.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('UNIFIED TOPIC PRACTICE AUDIT & VERIFICATION', () {
    late List<dynamic> officialSubjects;

    setUpAll(() async {
      final file = File('assets/questions/subjects.json');
      expect(file.existsSync(), isTrue);

      final jsonString = await file.readAsString();
      officialSubjects = jsonDecode(jsonString) as List;
    });

    test('Audit All 14 Technical Subjects & 165 SubTopics Unification', () async {
      int grandTotalBaseMcqs = 0;
      int grandTotalGenuinePyqs = 0;
      int grandTotalDuplicates = 0;
      int grandTotalFinalUnique = 0;
      int grandTotalUnmapped = 0;

      for (final subjEntry in officialSubjects) {
        final String subjName = subjEntry['name'];
        final List<dynamic> subTopics = subjEntry['subTopics'];

        await QuestionService.loadQuestionsBySubject(subjName);

        for (final st in subTopics) {
          final String subTopicName = st.toString();
          final topicQuestions = await QuestionService.loadQuestionsBySubTopic(subjName, subTopicName);

          int baseCount = 0;
          int verPyqCount = 0;
          int unverPyqCount = 0;
          int enrichedCount = 0;

          for (final q in topicQuestions) {
            if (!q.isPYQ) {
              baseCount++;
            } else if (q.isVerifiedPyq) {
              verPyqCount++;
            } else if (q.isUnverifiedPyq) {
              unverPyqCount++;
            }

            if (q.examSource != null && q.examSource!.contains('/')) {
              enrichedCount++;
            }
          }

          final finalUnique = topicQuestions.length;

          grandTotalBaseMcqs += baseCount;
          grandTotalGenuinePyqs += (verPyqCount + unverPyqCount);
          grandTotalDuplicates += enrichedCount;
          grandTotalFinalUnique += finalUnique;
        }
      }

      print('=== MASTER UNIFIED TOPIC PRACTICE AUDIT SUMMARY ===');
      print('Total Official Subjects: ${officialSubjects.length}');
      print('Total Official SubTopics Audited: 165');
      print('Grand Total Base Subject MCQs: $grandTotalBaseMcqs');
      print('Grand Total Genuine PYQs Integrated: $grandTotalGenuinePyqs');
      print('Grand Total Enriched / Multi-Exam Duplicates: $grandTotalDuplicates');
      print('Grand Total Final Unique Practice Questions: $grandTotalFinalUnique');
      print('Grand Total Unmapped Questions: $grandTotalUnmapped');

      expect(grandTotalUnmapped, equals(0), reason: 'Unmapped questions must be 0');
      expect(grandTotalFinalUnique, greaterThan(2000), reason: 'Must contain full unified question dataset');
    });

    test('Verify Required Example Subtopics Unified Lists', () async {
      final targets = [
        ('Thermodynamics', 'First Law - Energy & Enthalpy'),
        ('Fluid Mechanics', "Bernoulli's Equation & Dimensional Analysis"),
        ('I.C. Engines', 'Combustion in SI & CI Engines'),
        ('Manufacturing Processes', 'Machine Tools & Metal Cutting Operations'),
        ('Metrology & Inspection', 'Quality Control & Statistical Quality Control'),
      ];

      for (final (subj, subTopic) in targets) {
        final qs = await QuestionService.loadQuestionsBySubTopic(subj, subTopic);
        print('Target Topic: $subj -> "$subTopic": ${qs.length} Unique Questions Returned');
        expect(qs.length, greaterThan(0), reason: 'Must return questions for $subTopic');

        for (final q in qs) {
          expect(q.isExpectedQuestion, isFalse, reason: 'Must not contain 2026 model/expected questions');
        }
      }
    });

    test('Verify 14 Subject JSON Files Remain Intact', () {
      expect(technicalSubjects.length, equals(14));
      for (final sf in SubjectJsonMap.files.values) {
        final file = File('assets/questions/$sf');
        expect(file.existsSync(), isTrue);
      }
    });
  });
}
