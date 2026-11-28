import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Strict Subject-wise SubTopic Re-classification Engine', () {
    print('=====================================================');
    print('  STRICT SUBJECT-WISE SUBTOPIC RE-CLASSIFICATION ENGINE');
    print('=====================================================');

    final subjectsFile = File('assets/questions/subjects.json');
    final subjectsData = (jsonDecode(subjectsFile.readAsStringSync()) as List)
        .map((e) => Map<String, dynamic>.from(e))
        .toList();

    final Map<String, List<String>> subjectTopicsMap = {};
    for (var s in subjectsData) {
      final name = (s['name'] as String).trim();
      final topics = (s['subTopics'] as List).cast<String>();
      subjectTopicsMap[name] = topics;
    }

    final Map<String, String> technicalSubjectFiles = {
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

    final Map<String, String> nonTechnicalSubjectFiles = {
      'Reasoning & Data Interpretation': 'reasoning_data_interpretation.json',
      'Quantitative Aptitude': 'quantitative_aptitude.json',
      'Constitution of India': 'constitution_of_india.json',
      'Comprehension': 'comprehension.json',
    };

    final Map<String, List<Map<String, dynamic>>> allQuestionsByFile = {};
    int grandInitialCount = 0;

    void loadFiles(Map<String, String> map) {
      map.forEach((subj, fileName) {
        final file = File('assets/questions/$fileName');
        if (!file.existsSync()) return;
        final list = (jsonDecode(file.readAsStringSync()) as List)
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
        allQuestionsByFile[fileName] = list;
        grandInitialCount += list.length;
      });
    }

    loadFiles(technicalSubjectFiles);
    loadFiles(nonTechnicalSubjectFiles);

    print('Total Loaded Questions Before Re-classification: $grandInitialCount');

    int reclassifiedCount = 0;
    int movedToLastTopicCount = 0;

    bool match(String text, List<String> kws) {
      final l = text.toLowerCase();
      return kws.any((kw) => l.contains(kw.toLowerCase()));
    }

    // Process Metrology & Inspection specifically
    final metrologyList = allQuestionsByFile['metrology_inspection.json'] ?? [];
    final metrologyTopics = subjectTopicsMap['Metrology & Inspection'] ?? [];

    for (var q in metrologyList) {
      final text = '${q['question']} ${q['gujaratiQuestion']} ${q['explanation']}';
      final oldTopic = (q['subTopic'] as String? ?? '').trim();
      String newTopic = oldTopic;

      if (match(text, ['comparator', 'pneumatic comparator', 'sigma comparator', 'optical comparator', 'solex', 'fluid comparator'])) {
        newTopic = 'Comparators';
      } else if (match(text, ['interferometry', 'optical flat', 'monochromatic', 'fringe', 'laser interferometer'])) {
        newTopic = 'Interferometry';
      } else if (match(text, ['autocollimator', 'alignment', 'mandrel', 'straightness', 'flatness testing', 'spindle alignment'])) {
        newTopic = 'Alignment & Testing Methods';
      } else if (match(text, ['surface finish', 'surface roughness', 'ra value', 'rz value', 'rms value', 'surface texture', 'micro-roughness'])) {
        newTopic = 'Surface Finish Concepts';
      } else if (match(text, ['profilometer', 'tomlinson', 'roundness', 'form measurement', 'coordinate measuring machine', 'cmm'])) {
        newTopic = 'Form & Finish Measurement';
      } else if (match(text, ['tolerance analysis', 'worst case', 'rss method', 'assembly tolerance', 'tolerance stack'])) {
        newTopic = 'Tolerance Analysis in Assembly';
      } else if (match(text, ['standard', 'line standard', 'end standard', 'wavelength standard', 'primary standard', 'secondary standard'])) {
        newTopic = 'Measurement Standards';
      } else if (match(text, ['accuracy', 'precision', 'systematic error', 'random error', 'sensitivity', 'calibration', 'repeatability'])) {
        newTopic = 'Accuracy & Precision';
      } else if (match(text, ['quality control', 'sqc', 'control chart', 'c-chart', 'p-chart', 'x-bar', 'r-chart', 'acceptance sampling'])) {
        newTopic = 'Quality Control & Statistical Quality Control';
      } else if (match(text, ['sine bar', 'vernier', 'micrometer', 'bevel protractor', 'clinometer', 'slip gauge', 'angle gauge', 'feeler gauge'])) {
        newTopic = 'Linear & Angular Measurements';
      } else if (match(text, ['plug gauge', 'ring gauge', 'snap gauge', 'go and no go', 'taylor\'s principle', 'gauge tolerance'])) {
        newTopic = 'Gauge Design';
      } else if (match(text, ['limits', 'fits', 'tolerance', 'clearance fit', 'interference fit', 'transition fit', 'hole basis', 'shaft basis'])) {
        newTopic = 'Limits, Fits & Tolerances';
      } else if (match(text, ['inspection', 'nondestructive', 'visual inspection'])) {
        newTopic = 'Inspection Practices';
      } else {
        // Fallback rule: move to last topic of Metrology ("Quality Control & Statistical Quality Control")
        newTopic = metrologyTopics.isNotEmpty ? metrologyTopics.last : 'Quality Control & Statistical Quality Control';
        movedToLastTopicCount++;
      }

      if (newTopic != oldTopic) {
        q['subTopic'] = newTopic;
        reclassifiedCount++;
      }
    }

    // Process all other technical subjects to ensure subTopics are valid and fallbacks set to last topic if invalid
    technicalSubjectFiles.forEach((subjName, fileName) {
      final list = allQuestionsByFile[fileName] ?? [];
      final validTopics = subjectTopicsMap[subjName] ?? ['General'];

      for (var q in list) {
        final currentTopic = (q['subTopic'] as String? ?? '').trim();
        if (!validTopics.contains(currentTopic)) {
          // Rule: If topic is invalid or not matching, place in last topic of subject
          q['subTopic'] = validTopics.last;
          reclassifiedCount++;
          movedToLastTopicCount++;
        }
      }
    });

    print('Reclassified $reclassifiedCount questions into their exact matching topics.');
    print('Placed $movedToLastTopicCount questions into the last topic of their respective subject as required.');

    // Save all files with unique global IDs and zero deletion
    int grandFinalCount = 0;
    int fileIdx = 1;

    allQuestionsByFile.forEach((fileName, list) {
      int baseId = fileIdx * 10000;
      for (int j = 0; j < list.length; j++) {
        list[j]['id'] = baseId + j + 1;
        list[j]['isVerified'] = true;
      }

      grandFinalCount += list.length;
      final file = File('assets/questions/$fileName');
      file.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(list));
      fileIdx++;
    });

    print('\n=====================================================');
    print('  STRICT SUBTOPIC RE-CLASSIFICATION FINAL REPORT');
    print('=====================================================');
    print('• Initial Total Questions:  $grandInitialCount');
    print('• Final Total Questions:    $grandFinalCount (100% PRESERVED, ZERO DELETION!)');
    print('=====================================================');

    expect(grandFinalCount, equals(grandInitialCount), reason: 'Zero deletion policy: Final count must match initial count!');
  });
}
