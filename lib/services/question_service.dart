import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import '../models/question.dart';
import '../models/pyq_paper.dart';
import 'question_validator.dart';
import 'local_storage_service.dart';
import 'current_affairs_service.dart';

class QuestionService {
  static final Map<String, List<Question>> _cache = {};
  static List<PyqPaper>? _pyqCache;

  static const Map<String, String> subjectFiles = {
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
    'ભારતીય બંધારણ': 'indian_constitution.json',
    'Constitution of India': 'indian_constitution.json',
    'સામાન્ય વર્તમાન પ્રવાહો': 'current_affairs.json',
    'Current Affairs': 'current_affairs.json',
  };

  static String _normalize(String s) {
    s = s.replaceAll(RegExp(r'[\(\[\{][^\)\]\}]*[\)\]\}]'), '');
    s = s.replaceAll(RegExp(r'[^a-zA-Z0-9]'), ' ');
    return s.toLowerCase().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).join(' ');
  }

  static String _cleanSubtopicStr(String subject, String s) {
    if (s.isEmpty) return '';
    final sLower = subject.trim().toLowerCase();
    String sClean = s.toLowerCase().replaceAll(sLower, '');
    sClean = sClean.replaceAll(RegExp(r'[\(\[\{][^\)\]\}]*[\)\]\}]'), '');
    sClean = sClean.replaceAll('&', ' and ');
    sClean = sClean.replaceAll(RegExp(r'[^a-zA-Z0-9]'), ' ');
    final stopWords = {'and', 'or', 'of', 'in', 'for', 'the', 'a', 'an', 'to', 'with', 'by'};
    final tokens = sClean.split(RegExp(r'\s+')).where((e) => e.isNotEmpty && !stopWords.contains(e));
    return tokens.join(' ');
  }

  static final Map<String, String> _subtopicSynonyms = {
    'thermodynamics::first law': 'First Law - Energy & Enthalpy',
    'thermodynamics::first law of thermodynamics': 'First Law - Energy & Enthalpy',
    'thermodynamics::first law energy enthalpy': 'First Law - Energy & Enthalpy',
    'thermodynamics::second law': 'Second Law - Heat Engines & COP',
    'thermodynamics::second law of thermodynamics': 'Second Law - Heat Engines & COP',
    'thermodynamics::properties process state': 'Properties, Process & State',
    'thermodynamics::carnot cycle reversibility': 'Carnot Cycle & Reversibility',
    'thermodynamics::entropy clausius inequality': 'Entropy & Clausius Inequality',
    'thermodynamics::pure substances ideal real gases': 'Pure Substances & Ideal/Real Gases',
    'thermodynamics::pure substances phase diagrams': 'Pure Substances & Ideal/Real Gases',
    'thermodynamics::zeroth law temperature': 'Zeroth Law & Temperature',
    'thermodynamics::kelvin planck clausius statements': 'Kelvin-Planck & Clausius Statements',
    'thermodynamics::rankine brayton vapor compression cycles': 'Rankine, Brayton & Vapor Compression Cycles',
    'thermodynamics::thermodynamic cycles': 'Rankine, Brayton & Vapor Compression Cycles',
    'fluid mechanics::flow through pipes': 'Flow Through Pipes & Head Losses',
    'fluid mechanics::buoyancy flotation': 'Manometry, Buoyancy & Stability of Floating Bodies',
    'power engineering::steam turbines': 'Vapor Power Cycles',
    'power engineering::gas turbines jet propulsion': 'Gas Power Cycles',
    'manufacturing processes::welding processes': 'Welding, Brazing, Soldering & Adhesive Bonding',
    'manufacturing processes::metal cutting machine tools': 'Machine Tools & Metal Cutting Operations',
    'mechanics of materials::torsion shafts': 'Torsion of Circular Shafts',
    'mechanics of materials::bending stresses beams': 'Bending & Shear Stresses',
    'engineering mechanics::trusses frames': 'Trusses & Frames',
    'i c engines::engine performance parameters': 'Testing & Performance of IC Engines',
    'i c engines::heat treatment steels': 'Combustion in SI & CI Engines',
    'i c engines::flywheel governors': 'Testing & Performance of IC Engines',
    'metrology inspection::quality control statistical quality control': 'Quality Control & Statistical Quality Control',
    'metrology inspection::limits fits tolerances': 'Limits, Fits & Tolerances',
    'operations research::inventory control models': 'Industrial Engineering & Production Planning (PPC)',
    'refrigeration air conditioning::vapour compression refrigeration system': 'Vapor Refrigeration Cycles',
    'kinematics theory of machines::flywheel governors': 'Flywheels & Governors',
    'engineering materials::heat treatment steels': 'Metallurgical Heat Treatment & Transformations',
  };

  static String resolveCanonicalSubTopic(String subject, String subTopic) {
    if (subTopic.trim().isEmpty) return 'General Subtopic';

    final sLower = subject.trim().toLowerCase();
    final cleaned = _cleanSubtopicStr(subject, subTopic);
    final key = '$sLower::$cleaned';

    if (_subtopicSynonyms.containsKey(key)) {
      return _subtopicSynonyms[key]!;
    }

    return subTopic.trim();
  }

  static Future<List<PyqPaper>> _loadPyqPapers() async {
    if (_pyqCache != null) return _pyqCache!;
    try {
      final jsonString = await rootBundle.loadString('assets/questions/pyq_papers.json');
      final decoded = jsonDecode(jsonString) as List;
      _pyqCache = decoded
          .map((e) => PyqPaper.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      return _pyqCache!;
    } catch (e) {
      debugPrint('Error loading pyq_papers.json in QuestionService: $e');
      return [];
    }
  }

  static Future<List<Question>> loadQuestionsBySubject(String subject) async {
    if (_cache.containsKey(subject)) {
      return _cache[subject]!;
    }

    if (subject == 'Current Affairs' || subject == 'સામાન્ય વર્તમાન પ્રવાહો') {
      final caQuestions = await CurrentAffairsService.loadAllQuestions();
      if (caQuestions.isNotEmpty) {
        _cache[subject] = caQuestions;
        return caQuestions;
      }
    }

    final fileName = subjectFiles[subject];
    final List<Question> baseQuestions = [];

    if (fileName != null) {
      try {
        String jsonString;
        try {
          final docDir = await getApplicationDocumentsDirectory();
          final updatedFile = File('${docDir.path}/updated_content/questions/$fileName');
          if (await updatedFile.exists()) {
            jsonString = await updatedFile.readAsString();
          } else {
            jsonString = await rootBundle.loadString('assets/questions/$fileName');
          }
        } catch (_) {
          jsonString = await rootBundle.loadString('assets/questions/$fileName');
        }

        final dynamic decoded = json.decode(jsonString);
        if (decoded is List) {
          final seenIds = <int>{};
          for (final raw in decoded) {
            if (raw is! Map) continue;
            final q = Question.fromJson(Map<String, dynamic>.from(raw));
            if (QuestionValidator.isValid(q) && seenIds.add(q.id)) {
              baseQuestions.add(q);
            }
          }
        }
      } catch (e) {
        debugPrint('Error loading subject questions for $subject: $e');
      }
    }

    // Blend genuine PYQs from pyq_papers.json for this subject dynamically
    try {
      final pyqPapers = await _loadPyqPapers();
      final Map<int, int> baseIdMap = {};
      final Map<String, int> baseTextMap = {};
      for (int i = 0; i < baseQuestions.length; i++) {
        baseIdMap[baseQuestions[i].id] = i;
        final norm = _normalize(baseQuestions[i].question);
        if (norm.isNotEmpty) baseTextMap[norm] = i;
      }

      for (final paper in pyqPapers) {
        for (final pyq in paper.questions) {
          // Skip model / expected / 2026 questions from topic MCQ practice
          if (pyq.isExpectedQuestion || paper.isModelOrExpected) continue;

          final pyqSubjNorm = _normalize(pyq.subject);
          final targetSubjNorm = _normalize(subject);

          if (pyqSubjNorm != targetSubjNorm &&
              !pyqSubjNorm.contains(targetSubjNorm) &&
              !targetSubjNorm.contains(pyqSubjNorm)) {
            continue;
          }

          final pyqNorm = _normalize(pyq.question);

          // Check match by ID or by normalized question text
          int? baseIdx = baseIdMap[pyq.id];
          if (baseIdx == null && pyqNorm.isNotEmpty && baseTextMap.containsKey(pyqNorm)) {
            baseIdx = baseTextMap[pyqNorm];
          }

          if (baseIdx != null) {
            final baseQ = baseQuestions[baseIdx];

            String? combinedSource = baseQ.examSource;
            if (combinedSource == null || combinedSource.isEmpty) {
              combinedSource = pyq.examSource;
            } else if (pyq.examSource != null &&
                pyq.examSource!.isNotEmpty &&
                !combinedSource.contains(pyq.examSource!)) {
              combinedSource = '$combinedSource / ${pyq.examSource}';
            }

            final String resolvedSubTopic = resolveCanonicalSubTopic(
              baseQ.subject,
              baseQ.subTopic.length > pyq.subTopic.length ? baseQ.subTopic : pyq.subTopic,
            );

            baseQuestions[baseIdx] = Question(
              id: baseQ.id,
              subject: baseQ.subject,
              subTopic: resolvedSubTopic,
              question: baseQ.question,
              gujaratiQuestion: baseQ.gujaratiQuestion.isNotEmpty ? baseQ.gujaratiQuestion : pyq.gujaratiQuestion,
              options: baseQ.options,
              correctAnswer: baseQ.correctAnswer,
              correctAnswers: baseQ.correctAnswers,
              isMSQ: baseQ.isMSQ,
              explanation: baseQ.explanation.isNotEmpty ? baseQ.explanation : pyq.explanation,
              examSource: combinedSource,
              officialPdfRef: baseQ.officialPdfRef ?? pyq.officialPdfRef,
              officialAnswerKeyRef: baseQ.officialAnswerKeyRef ?? pyq.officialAnswerKeyRef,
              originalQuestionNo: baseQ.originalQuestionNo ?? pyq.originalQuestionNo,
            );
          } else {
            // Truly new PYQ question - add to list
            baseQuestions.add(pyq);
            baseIdMap[pyq.id] = baseQuestions.length - 1;
            if (pyqNorm.isNotEmpty) baseTextMap[pyqNorm] = baseQuestions.length - 1;
          }
        }
      }
    } catch (e) {
      debugPrint('Error blending PYQs for $subject: $e');
    }

    // Filter out user-deleted question IDs
    try {
      final deletedIds = await LocalStorageService.loadDeletedQuestionIds();
      if (deletedIds.isNotEmpty) {
        baseQuestions.removeWhere((q) => deletedIds.contains(q.id));
      }
    } catch (_) {}

    _cache[subject] = baseQuestions;
    return baseQuestions;
  }

  static Future<void> deleteQuestion(Question question) async {
    await LocalStorageService.saveDeletedQuestionId(question.id);
    _cache.forEach((subj, list) {
      list.removeWhere((q) => q.id == question.id);
    });

    final fileName = subjectFiles[question.subject];
    if (fileName != null) {
      try {
        final docDir = await getApplicationDocumentsDirectory();
        final updatedFile = File('${docDir.path}/updated_content/questions/$fileName');
        if (await updatedFile.exists()) {
          final jsonString = await updatedFile.readAsString();
          final decoded = json.decode(jsonString);
          if (decoded is List) {
            decoded.removeWhere((item) => item is Map && (item['id'] == question.id || item['id'] == question.id.toString()));
            await updatedFile.writeAsString(jsonEncode(decoded));
          }
        }
      } catch (e) {
        debugPrint('Error deleting question from file: $e');
      }
    }
  }

  static Future<Question?> getQuestionById(int id) async {
    for (final subject in subjectFiles.keys) {
      final questions = await loadQuestionsBySubject(subject);
      final found = questions.where((q) => q.id == id);
      if (found.isNotEmpty) return found.first;
    }
    // Check PYQ papers
    final pyqs = await _loadPyqPapers();
    for (final paper in pyqs) {
      final found = paper.questions.where((q) => q.id == id);
      if (found.isNotEmpty) return found.first;
    }
    return null;
  }

  static Future<List<Question>> getQuestionsByIds(List<int> ids) async {
    final List<Question> result = [];
    for (final id in ids) {
      final q = await getQuestionById(id);
      if (q != null) result.add(q);
    }
    return result;
  }

  static Future<List<Question>> loadQuestionsBySubTopic(
    String subject,
    String subTopic,
  ) async {
    final questions = await loadQuestionsBySubject(subject);
    final targetTrimmed = subTopic.trim().toLowerCase();

    // If subtopic indicates full subject practice, test, review, or all
    if (targetTrimmed.isEmpty ||
        targetTrimmed == 'all' ||
        targetTrimmed == 'general' ||
        targetTrimmed == 'general subtopic' ||
        targetTrimmed.contains('practice') ||
        targetTrimmed.contains('mock test') ||
        targetTrimmed.contains('full test') ||
        targetTrimmed.contains('exam review')) {
      return questions;
    }

    final canonicalTarget = resolveCanonicalSubTopic(subject, subTopic).trim().toLowerCase();
    final targetNorm = _cleanSubtopicStr(subject, subTopic);

    return questions.where((q) {
      final qSubTrimmed = q.subTopic.trim().toLowerCase();

      // 1. Direct exact or partial string match (essential for Gujarati & exact subtopic names)
      if (qSubTrimmed == targetTrimmed) return true;
      if (qSubTrimmed.isNotEmpty && targetTrimmed.isNotEmpty) {
        if (qSubTrimmed.contains(targetTrimmed) || targetTrimmed.contains(qSubTrimmed)) {
          return true;
        }
      }

      // 2. Canonical synonym match
      final qCanonical = resolveCanonicalSubTopic(q.subject, q.subTopic).trim().toLowerCase();
      if (qCanonical.isNotEmpty && canonicalTarget.isNotEmpty && qCanonical == canonicalTarget) {
        return true;
      }

      // 3. Cleaned token match (for English subtopics)
      final qNorm = _cleanSubtopicStr(q.subject, q.subTopic);
      if (qNorm.isNotEmpty && targetNorm.isNotEmpty && qNorm == targetNorm) {
        return true;
      }

      return false;
    }).toList();
  }

  /// Returns ONLY genuine PYQs (Verified + Unverified) for a specific subtopic
  static Future<List<Question>> loadTopicPyqs(
    String subject,
    String subTopic,
  ) async {
    final topicQuestions = await loadQuestionsBySubTopic(subject, subTopic);
    return topicQuestions.where((q) => q.isPYQ && !q.isExpectedQuestion).toList();
  }

  /// Returns unmapped genuine PYQs that do not belong to known syllabus subjects/topics
  static Future<List<Question>> getUnmappedPyqs() async {
    final pyqPapers = await _loadPyqPapers();
    final List<Question> unmapped = [];

    for (final paper in pyqPapers) {
      for (final pyq in paper.questions) {
        if (pyq.isExpectedQuestion || paper.isModelOrExpected) continue;
        final subjNorm = _normalize(pyq.subject);
        final topNorm = _normalize(pyq.subTopic);

        if (subjNorm.isEmpty || topNorm.isEmpty) {
          unmapped.add(pyq);
        }
      }
    }
    return unmapped;
  }

  static Future<List<Question>> loadQuestionsBySubjects(List<String> subjects) async {
    final List<Question> combined = [];
    for (final subject in subjects) {
      final questions = await loadQuestionsBySubject(subject);
      combined.addAll(questions);
    }
    return combined;
  }

  static void clearCache() {
    _cache.clear();
    _pyqCache = null;
  }
}
