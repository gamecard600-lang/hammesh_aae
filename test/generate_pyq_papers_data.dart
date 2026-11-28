import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Extract and structure PYQ Papers into pyq_papers.json', () {
    final questionsDir = Directory('assets/questions');
    final jsonFiles = questionsDir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.json') && !f.path.endsWith('subjects.json') && !f.path.endsWith('pyq_sources.json') && !f.path.endsWith('pyq_papers.json') && !f.path.endsWith('nontechnical_syllabus.json'))
        .toList();

    final List<Map<String, dynamic>> gsssbPyqs = [];
    final List<Map<String, dynamic>> gwssbPyqs = [];
    final List<Map<String, dynamic>> gpscPyqs = [];
    final List<Map<String, dynamic>> sscJePyqs = [];

    for (final file in jsonFiles) {
      final decoded = jsonDecode(file.readAsStringSync());
      if (decoded is! List) continue;
      final list = decoded
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

      for (var q in list) {
        final src = (q['examSource'] ?? q['pyqReference'] ?? '').toString().toLowerCase();
        final isPyq = q['isPYQ'] == true || src.contains('gsssb') || src.contains('gwssb') || src.contains('gpsc') || src.contains('ssc');

        if (!isPyq) continue;

        // Clean redundant/unused fields for compact file size
        q.remove('sourceType');
        q.remove('isVerified');
        q.remove('isPYQ');
        q.remove('needsTopicReview');
        if (q['isMSQ'] == false) q.remove('isMSQ');
        final ca = q['correctAnswer'];
        final cas = q['correctAnswers'];
        if (cas is List && cas.length == 1 && cas.first == ca) {
          q.remove('correctAnswers');
        }

        if (src.contains('gwssb')) {
          gwssbPyqs.add(q);
        } else if (src.contains('gpsc')) {
          gpscPyqs.add(q);
        } else if (src.contains('ssc') || src.contains('je')) {
          sscJePyqs.add(q);
        } else {
          gsssbPyqs.add(q);
        }
      }
    }

    final papers = [
      {
        'id': 'gsssb_aae_2023',
        'title': 'GSSSB AAE Mechanical 2023 Official Paper',
        'examName': 'GSSSB Additional Assistant Engineer (Mechanical)',
        'year': 2023,
        'advertisementNo': '195/2022-23',
        'totalQuestions': gsssbPyqs.length,
        'category': 'GSSSB',
        'questions': gsssbPyqs,
      },
      {
        'id': 'gwssb_aae_2021',
        'title': 'GWSSB AAE Mechanical 2021 Official Paper',
        'examName': 'GWSSB Assistant Engineer / AAE Mechanical',
        'year': 2021,
        'advertisementNo': 'GWSSB/2021/04',
        'totalQuestions': gwssbPyqs.length,
        'category': 'GWSSB',
        'questions': gwssbPyqs,
      },
      {
        'id': 'gpsc_ae_2022',
        'title': 'GPSC Assistant Engineer (Mechanical) 2022 Paper',
        'examName': 'GPSC AE Mechanical Class-2',
        'year': 2022,
        'advertisementNo': '120/2021-22',
        'totalQuestions': gpscPyqs.length,
        'category': 'GPSC',
        'questions': gpscPyqs,
      },
      {
        'id': 'ssc_je_2022',
        'title': 'SSC JE Mechanical Selected PYQs',
        'examName': 'SSC Junior Engineer Mechanical',
        'year': 2022,
        'advertisementNo': 'SSC-JE-2022',
        'totalQuestions': sscJePyqs.length,
        'category': 'SSC_JE',
        'questions': sscJePyqs,
      },
    ];

    final pyqPaperFile = File('assets/questions/pyq_papers.json');
    String jsonString = const JsonEncoder.withIndent('  ').convert(papers);

    // Format "options" inline to keep file compact and under IDE max filesize limit
    jsonString = jsonString.replaceAllMapped(
      RegExp(r'"options":\s*\[[\s\S]*?\]'),
      (match) {
        final raw = match.group(0)!;
        try {
          final opts = jsonDecode(raw.substring('"options": '.length));
          return '"options": ${jsonEncode(opts)}';
        } catch (_) {
          return raw;
        }
      },
    );

    pyqPaperFile.writeAsStringSync(jsonString);

    print('=== GENERATED PYQ PAPERS FILE ===');
    print('GSSSB AAE PYQs: ${gsssbPyqs.length}');
    print('GWSSB AAE PYQs: ${gwssbPyqs.length}');
    print('GPSC AE PYQs: ${gpscPyqs.length}');
    print('SSC JE PYQs: ${sscJePyqs.length}');
    print('Saved to ${pyqPaperFile.path}');
  });
}
