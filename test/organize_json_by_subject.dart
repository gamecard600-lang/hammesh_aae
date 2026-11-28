import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Organize questions into matching subject JSON files', () {
    final Map<String, String> subjectToFileMap = {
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

    final Map<String, List<Map<String, dynamic>>> fileBuckets = {};
    subjectToFileMap.values.forEach((f) => fileBuckets[f] = []);

    for (final fileName in subjectToFileMap.values) {
      final file = File('assets/questions/$fileName');
      if (!file.existsSync()) continue;
      final list = (jsonDecode(file.readAsStringSync()) as List)
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

      for (var q in list) {
        final subj = (q['subject'] as String? ?? '').trim();
        final targetFile = subjectToFileMap[subj] ?? fileName;
        fileBuckets[targetFile]?.add(q);
      }
    }

    print('=== RE-BUCKETING QUESTIONS TO MATCH SUBJECT FILES ===');
    int totalMoved = 0;
    fileBuckets.forEach((fileName, qList) {
      final file = File('assets/questions/$fileName');
      file.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(qList));
      print('Saved ${qList.length} questions to $fileName');
      totalMoved += qList.length;
    });

    print('Total re-bucketed questions: $totalMoved');
  });
}
