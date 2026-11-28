import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Count MCQs in Subject 11 (Metrology & Inspection)', () {
    final file = File('assets/questions/metrology_inspection.json');
    final questions = (jsonDecode(file.readAsStringSync()) as List)
        .map((e) => Map<String, dynamic>.from(e))
        .toList();

    final Map<String, int> topicCounts = {};
    for (var q in questions) {
      final t = (q['subTopic'] as String? ?? '').trim();
      topicCounts[t] = (topicCounts[t] ?? 0) + 1;
    }

    final subjectsFile = File('assets/questions/subjects.json');
    final subjects = jsonDecode(subjectsFile.readAsStringSync()) as List;
    final subj11 = subjects.firstWhere((s) => s['id'] == 11 || s['name'] == 'Metrology & Inspection');
    final subTopics = (subj11['subTopics'] as List).cast<String>();

    print('=== SUBJECT 11: METROLOGY & INSPECTION (${questions.length} TOTAL MCQs) ===');
    for (int i = 0; i < subTopics.length; i++) {
      final topicName = subTopics[i];
      final count = topicCounts[topicName] ?? 0;
      print('Topic ${i + 1}: "$topicName" -> $count MCQs');
    }
  });
}
