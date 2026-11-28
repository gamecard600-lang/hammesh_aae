import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Inspect all 14 technical subjects topic counts', () {
    final subjectsFile = File('assets/questions/subjects.json');
    final subjects = jsonDecode(subjectsFile.readAsStringSync()) as List;

    final Map<String, String> fileMap = {
      'Thermodynamics': 'thermodynamics.json',
      'Fluid Mechanics': 'fluid_mechanics.json',
      'Power Engineering': 'power_engineering.json',
      'I.C. Engines': 'ic_engines.json',
      'Refrigeration & Air Conditioning': 'refrigeration_air_conditioning.json',
      'Engineering Mechanics': 'engineering_mechanics.json',
      'Mechanics of Materials': 'mechanics_of_materials.json',
      'Kinematics & Theory of Machines': 'kinematics_theory_of_machines.json',
      'Engineering Materials': 'engineering_materials.json',
      'Manufacturing Processes': 'manufacturing_processes.json',
      'Metrology & Inspection': 'metrology_inspection.json',
      'Computer Integrated Manufacturing': 'computer_integrated_manufacturing.json',
      'Operations Research': 'operations_research.json',
      'Current Trends & Recent Advancements': 'current_trends_recent_advancements.json',
    };

    print('=== ALL 14 TECHNICAL SUBJECTS TOPIC AUDIT ===');
    int totalQuestionsAll = 0;

    for (var s in subjects) {
      final name = s['name'] as String;
      final fileName = fileMap[name];
      if (fileName == null) continue;

      final file = File('assets/questions/$fileName');
      if (!file.existsSync()) continue;

      final questions = jsonDecode(file.readAsStringSync()) as List;
      totalQuestionsAll += questions.length;

      final Map<String, int> counts = {};
      for (var q in questions) {
        final topic = (q['subTopic'] as String? ?? '').trim();
        counts[topic] = (counts[topic] ?? 0) + 1;
      }

      print('\nSubject: "$name" (${questions.length} total questions)');
      final subTopics = (s['subTopics'] as List).cast<String>();
      for (var t in subTopics) {
        final c = counts[t] ?? 0;
        print('   - "$t": $c questions');
      }
    }
    print('\nTOTAL QUESTIONS ACROSS 14 SUBJECTS: $totalQuestionsAll');
  });
}
