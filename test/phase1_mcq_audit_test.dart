import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Phase 1 - Comprehensive MCQ Audit & Verification', () {
    final questionsDir = Directory('assets/questions');
    expect(questionsDir.existsSync(), isTrue, reason: 'assets/questions directory must exist');

    final jsonFiles = questionsDir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.json') && !f.path.endsWith('subjects.json') && !f.path.endsWith('pyq_sources.json') && !f.path.endsWith('nontechnical_syllabus.json'))
        .toList();

    int totalQuestions = 0;
    int totalDuplicates = 0;
    int totalAnswerKeyExp = 0;
    int totalInvalidOptions = 0;
    final Map<int, String> seenIds = {};
    final Map<String, List<Map<String, dynamic>>> fileQuestions = {};
    final List<String> auditLogs = [];

    for (final file in jsonFiles) {
      final fileName = file.path.split(Platform.pathSeparator).last;
      final content = file.readAsStringSync();
      final decoded = jsonDecode(content);

      if (decoded is! List) continue;

      final List<Map<String, dynamic>> questions = [];
      for (int i = 0; i < decoded.length; i++) {
        final q = Map<String, dynamic>.from(decoded[i]);
        questions.add(q);

        final int id = q['id'] is num ? (q['id'] as num).toInt() : (int.tryParse(q['id']?.toString() ?? '') ?? 0);
        final String explanation = (q['explanation'] as String? ?? '').trim();
        final List options = q['options'] is List ? q['options'] as List : [];
        final int correctAnswer = (q['correctAnswer'] as num?)?.toInt() ?? 0;

        totalQuestions++;

        // Duplicate ID check
        if (seenIds.containsKey(id)) {
          totalDuplicates++;
          auditLogs.add('DUPLICATE ID $id found in $fileName (previously in ${seenIds[id]})');
        } else {
          seenIds[id] = fileName;
        }

        // Option & Answer Bounds check
        if (options.isEmpty || correctAnswer < 0 || correctAnswer >= options.length) {
          totalInvalidOptions++;
          auditLogs.add('INVALID OPTION INDEX: ID $id in $fileName: options count ${options.length}, correctAnswer $correctAnswer');
        }

        // Answer key citation check
        if (explanation.contains('Answer Key મુજબ') || explanation.contains('આન્સર કી મુજબ')) {
          totalAnswerKeyExp++;
        }
      }

      fileQuestions[fileName] = questions;
    }

    print('=== PHASE 1 MCQ AUDIT SUMMARY ===');
    print('Total Questions Audited: $totalQuestions');
    print('Total Duplicate IDs Found: $totalDuplicates');
    print('Total Invalid Option/Answer Indices: $totalInvalidOptions');
    print('Total Explanations with "Answer Key મુજબ": $totalAnswerKeyExp');

    // Subject 8 (kinematics_theory_of_machines.json) Topic 4 audit
    final tomQuestions = fileQuestions['kinematics_theory_of_machines.json'] ?? [];
    print('\n=== Subject 8 (Kinematics & Theory of Machines) Topic Breakdown ===');
    final Map<String, int> topicCounts = {};
    for (var q in tomQuestions) {
      final topic = (q['subTopic'] as String? ?? '').trim();
      topicCounts[topic] = (topicCounts[topic] ?? 0) + 1;
    }
    topicCounts.forEach((topic, count) {
      print(' - "$topic": $count questions');
    });

    // Inspect Topic 4 ("Dynamic Analysis of Linkages")
    print('\n=== Questions under Topic 4 ("Dynamic Analysis of Linkages") ===');
    int topic4Count = 0;
    for (var q in tomQuestions) {
      final topic = (q['subTopic'] as String? ?? '').trim();
      if (topic == 'Dynamic Analysis of Linkages') {
        topic4Count++;
        print('ID ${q['id']}: ${q['question']} | subTopic: $topic');
      }
    }
    print('Total Topic 4 questions: $topic4Count');
  });
}
