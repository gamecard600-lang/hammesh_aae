import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Backup questions and perform deep content audit', () {
    final questionsDir = Directory('assets/questions');
    final backupDir = Directory('assets/backups/questions_v1');

    if (!backupDir.existsSync()) {
      backupDir.createSync(recursive: true);
    }

    final jsonFiles = questionsDir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))
        .toList();

    print('=== CREATING BACKUP ===');
    for (final file in jsonFiles) {
      final fileName = file.path.split(Platform.pathSeparator).last;
      final backupFile = File('${backupDir.path}/$fileName');
      file.copySync(backupFile.path);
    }
    print('Backed up ${jsonFiles.length} JSON files to ${backupDir.path}');

    // Load subjects.json to know all valid subjects and topics
    final subjectsFile = File('assets/questions/subjects.json');
    final subjectsData = jsonDecode(subjectsFile.readAsStringSync()) as List;

    print('\n=== VALID SUBJECTS & TOPICS IN APP ===');
    final Map<String, List<String>> validTopicsMap = {};
    for (var s in subjectsData) {
      final name = s['name'] as String;
      final topics = (s['subTopics'] as List).cast<String>();
      validTopicsMap[name] = topics;
      print('Subject: "$name" (${topics.length} topics)');
    }

    // Inspect each subject json
    int totalQuestionsAll = 0;
    int needsReviewCount = 0;
    final Map<String, List<Map<String, dynamic>>> allSubjectQuestions = {};

    for (final file in jsonFiles) {
      final fileName = file.path.split(Platform.pathSeparator).last;
      if (fileName == 'subjects.json' || fileName == 'pyq_sources.json' || fileName == 'nontechnical_syllabus.json') continue;

      final content = file.readAsStringSync();
      final decoded = jsonDecode(content) as List;

      final List<Map<String, dynamic>> questions = decoded.map((e) => Map<String, dynamic>.from(e)).toList();
      allSubjectQuestions[fileName] = questions;
      totalQuestionsAll += questions.length;

      for (var q in questions) {
        final exp = (q['explanation'] as String? ?? '');
        if (exp.contains('Answer Key મુજબ') || exp.contains('આન્સર કી મુજબ')) {
          needsReviewCount++;
        }
      }
    }

    print('\nTotal Questions Loaded across files: $totalQuestionsAll');
    print('Questions containing "Answer Key મુજબ": $needsReviewCount');
  });
}
