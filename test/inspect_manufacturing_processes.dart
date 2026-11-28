import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Inspect Manufacturing Processes topics and question counts', () {
    final file = File('assets/questions/manufacturing_processes.json');
    final questions = jsonDecode(file.readAsStringSync()) as List;

    final Map<String, List<Map<String, dynamic>>> topicMap = {};
    for (var item in questions) {
      final q = Map<String, dynamic>.from(item);
      final subTopic = (q['subTopic'] as String? ?? '').trim();
      topicMap.putIfAbsent(subTopic, () => []).add(q);
    }

    print('=== MANUFACTURING PROCESSES TOPIC COUNTS (${questions.length} total) ===');
    topicMap.forEach((topic, qList) {
      print(' - "$topic": ${qList.length} questions');
    });

    final subjectsFile = File('assets/questions/subjects.json');
    final subjects = jsonDecode(subjectsFile.readAsStringSync()) as List;
    final mfgSubject = subjects.firstWhere((s) => s['name'] == 'Manufacturing Processes');
    final subTopics = (mfgSubject['subTopics'] as List).cast<String>();

    print('\n=== SYLLABUS TOPICS MISSING / LOW QUESTIONS (< 30) ===');
    for (var t in subTopics) {
      final count = topicMap[t]?.length ?? 0;
      if (count < 30) {
        print(' - TOPIC "$t": currently has $count questions (Needs ${30 - count} more!)');
      }
    }
  });
}
