import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Subject-wise MCQ Inventory and Gujlish Language Quality Audit Report', () {
    print('=====================================================');
    print('  SUBJECT-WISE MCQ INVENTORY & GUJLISH QUALITY REPORT');
    print('=====================================================');

    final Map<String, String> technicalSubjectFiles = {
      '1. Thermodynamics': 'thermodynamics.json',
      '2. Fluid Mechanics': 'fluid_mechanics.json',
      '3. Power Engineering': 'power_engineering.json',
      '4. I.C. Engines': 'ic_engines.json',
      '5. Refrigeration & Air Conditioning': 'refrigeration_air_conditioning.json',
      '6. Engineering Mechanics': 'engineering_mechanics.json',
      '7. Mechanics of Materials': 'mechanics_of_materials.json',
      '8. Kinematics & Theory of Machines': 'kinematics_theory_of_machines.json',
      '9. Engineering Materials': 'engineering_materials.json',
      '10. Manufacturing Processes': 'manufacturing_processes.json',
      '11. Metrology & Inspection': 'metrology_inspection.json',
      '12. Computer Integrated Manufacturing': 'computer_integrated_manufacturing.json',
      '13. Operations Research': 'operations_research.json',
      '14. Current Trends & Recent Advancements': 'current_trends_recent_advancements.json',
    };

    final Map<String, String> nonTechnicalSubjectFiles = {
      '15. Reasoning & Data Interpretation': 'reasoning_data_interpretation.json',
      '16. Quantitative Aptitude': 'quantitative_aptitude.json',
      '17. Constitution of India': 'constitution_of_india.json',
      '18. Comprehension': 'comprehension.json',
    };

    int grandTotalMcqs = 0;
    int grandTotalTechnical = 0;
    int grandTotalNonTechnical = 0;
    int totalGujaratiQuestionCount = 0;
    int totalExplanationCount = 0;

    print('\n--- 🛠️ TECHNICAL SUBJECTS MCQ BREAKDOWN (Part-B) ---');
    technicalSubjectFiles.forEach((subjectName, fileName) {
      final file = File('assets/questions/$fileName');
      if (!file.existsSync()) {
        print(' - $subjectName: 0 MCQs (File missing)');
        return;
      }

      final list = (jsonDecode(file.readAsStringSync()) as List)
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

      int gujQCount = 0;
      int expCount = 0;
      for (var q in list) {
        final gujQ = (q['gujaratiQuestion'] as String? ?? '').trim();
        final exp = (q['explanation'] as String? ?? '').trim();
        if (gujQ.isNotEmpty) gujQCount++;
        if (exp.isNotEmpty) expCount++;
      }

      grandTotalTechnical += list.length;
      totalGujaratiQuestionCount += gujQCount;
      totalExplanationCount += expCount;

      final gujPct = list.isEmpty ? 100.0 : (gujQCount / list.length) * 100.0;
      print(' - $subjectName: ${list.length} MCQs (Gujlish Translation: ${gujPct.toStringAsFixed(1)}%)');
    });

    print('\n--- 📚 NON-TECHNICAL SUBJECTS MCQ BREAKDOWN (Part-A) ---');
    nonTechnicalSubjectFiles.forEach((subjectName, fileName) {
      final file = File('assets/questions/$fileName');
      if (!file.existsSync()) {
        print(' - $subjectName: 0 MCQs (File missing)');
        return;
      }

      final list = (jsonDecode(file.readAsStringSync()) as List)
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

      int gujQCount = 0;
      int expCount = 0;
      for (var q in list) {
        final gujQ = (q['gujaratiQuestion'] as String? ?? '').trim();
        final exp = (q['explanation'] as String? ?? '').trim();
        if (gujQ.isNotEmpty) gujQCount++;
        if (exp.isNotEmpty) expCount++;
      }

      grandTotalNonTechnical += list.length;
      totalGujaratiQuestionCount += gujQCount;
      totalExplanationCount += expCount;

      final gujPct = list.isEmpty ? 100.0 : (gujQCount / list.length) * 100.0;
      print(' - $subjectName: ${list.length} MCQs (Gujlish Translation: ${gujPct.toStringAsFixed(1)}%)');
    });

    grandTotalMcqs = grandTotalTechnical + grandTotalNonTechnical;

    print('\n=====================================================');
    print('  SUMMARY REPORT');
    print('=====================================================');
    print('• Total Technical MCQs (14 Subjects):     $grandTotalTechnical MCQs');
    print('• Total Non-Technical MCQs (4 Subjects):  $grandTotalNonTechnical MCQs');
    print('• GRAND TOTAL MCQS IN APP:               $grandTotalMcqs MCQs');
    print('• Total MCQs with Gujlish Translation:    $totalGujaratiQuestionCount / $grandTotalMcqs');
    print('• Total MCQs with Explanations:           $totalExplanationCount / $grandTotalMcqs');
    print('=====================================================');

    expect(grandTotalMcqs, greaterThan(3000));
  });
}
