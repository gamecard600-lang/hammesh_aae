import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import '../models/current_affairs_manifest.dart';
import '../models/question.dart';
import '../data/subject_json_map.dart';
import 'answer_checker.dart';
import 'local_storage_service.dart';
import 'question_validator.dart';

class CurrentAffairsStats {
  final int totalQuestions;
  final int attemptedQuestions;
  final int unattemptedQuestions;
  final int correctAnswers;
  final int incorrectAnswers;
  final Map<String, int> monthQuestionCounts;
  final Map<String, int> categoryQuestionCounts;

  const CurrentAffairsStats({
    required this.totalQuestions,
    required this.attemptedQuestions,
    required this.unattemptedQuestions,
    required this.correctAnswers,
    required this.incorrectAnswers,
    required this.monthQuestionCounts,
    required this.categoryQuestionCounts,
  });
}

class CurrentAffairsService {
  static const String _caVersionKey = 'current_affairs_local_version';
  static const String _caLastSyncTimeKey = 'current_affairs_last_sync_time';

  static CurrentAffairsManifest? _cachedManifest;
  static List<Question>? _cachedQuestions;

  static const List<String> availableMonths = [
    'June 2026',
    'July 2026',
    'August 2026',
    'September 2026',
    'October 2026',
    'November 2026',
  ];

  static const List<String> availableCategories = [
    'ગુજરાત રાજ્યના વર્તમાન પ્રવાહો',
    'ભારતના રાષ્ટ્રીય વર્તમાન પ્રવાહો',
    'આંતરરાષ્ટ્રીય વર્તમાન પ્રવાહો',
    'સરકારી યોજનાઓ અને નીતિઓ',
    'અર્થતંત્ર અને બજેટ',
    'વિજ્ઞાન અને ટેકનોલોજી',
    'રમતગમત અને ટુર્નામેન્ટ',
    'પુરસ્કારો અને સન્માન',
    'મહત્વની નિમણૂકો અને હોદ્દાઓ',
    'અહેવાલો અને સૂચકાંક',
  ];

  static void clearCache() {
    _cachedManifest = null;
    _cachedQuestions = null;
  }

  /// Loads current active manifest (from updated_content or bundled assets)
  static Future<CurrentAffairsManifest> loadManifest() async {
    if (_cachedManifest != null) return _cachedManifest!;

    try {
      String jsonString;
      try {
        final docDir = await getApplicationDocumentsDirectory();
        final updatedManifestFile = File('${docDir.path}/updated_content/current_affairs/manifest.json');
        if (await updatedManifestFile.exists()) {
          jsonString = await updatedManifestFile.readAsString();
        } else {
          jsonString = await rootBundle.loadString('assets/questions/current_affairs/manifest.json');
        }
      } catch (_) {
        jsonString = await rootBundle.loadString('assets/questions/current_affairs/manifest.json');
      }

      final decoded = json.decode(jsonString);
      _cachedManifest = CurrentAffairsManifest.fromJson(Map<String, dynamic>.from(decoded));
      return _cachedManifest!;
    } catch (e) {
      debugPrint('Error loading Current Affairs manifest: $e');
      _cachedManifest = const CurrentAffairsManifest(
        contentVersion: 1,
        schemaVersion: 1,
        lastUpdated: '2026-11-27T12:00:00Z',
        coveredFrom: '2026-06-01',
        coveredUntil: '2026-11-27',
        totalQuestions: 180,
        files: [],
      );
      return _cachedManifest!;
    }
  }

  /// Loads all Current Affairs questions
  static Future<List<Question>> loadAllQuestions({bool forceReload = false}) async {
    if (!forceReload && _cachedQuestions != null && _cachedQuestions!.isNotEmpty) {
      return _cachedQuestions!;
    }

    final List<Question> questions = [];
    final seenIds = <int>{};

    try {
      final manifest = await loadManifest();

      if (manifest.files.isNotEmpty) {
        for (final item in manifest.files) {
          try {
            String jsonStr;
            try {
              final docDir = await getApplicationDocumentsDirectory();
              final updatedFile = File('${docDir.path}/updated_content/current_affairs/${item.filename}');
              if (await updatedFile.exists()) {
                jsonStr = await updatedFile.readAsString();
              } else {
                jsonStr = await rootBundle.loadString('assets/questions/current_affairs/${item.filename}');
              }
            } catch (_) {
              jsonStr = await rootBundle.loadString('assets/questions/current_affairs/${item.filename}');
            }

            final decoded = json.decode(jsonStr);
            if (decoded is List) {
              for (final raw in decoded) {
                if (raw is! Map) continue;
                final q = Question.fromJson(Map<String, dynamic>.from(raw));
                if (QuestionValidator.isValid(q) && seenIds.add(q.id)) {
                  questions.add(q);
                }
              }
            }
          } catch (e) {
            debugPrint('Error reading Current Affairs file ${item.filename}: $e');
          }
        }
      }

      // If folder loading yielded no questions, load bundled master file as ultimate fallback
      if (questions.isEmpty) {
        String masterJson;
        try {
          final docDir = await getApplicationDocumentsDirectory();
          final updatedMaster = File('${docDir.path}/updated_content/questions/current_affairs.json');
          if (await updatedMaster.exists()) {
            masterJson = await updatedMaster.readAsString();
          } else {
            masterJson = await rootBundle.loadString('assets/questions/current_affairs.json');
          }
        } catch (_) {
          masterJson = await rootBundle.loadString('assets/questions/current_affairs.json');
        }

        final decoded = json.decode(masterJson);
        if (decoded is List) {
          for (final raw in decoded) {
            if (raw is! Map) continue;
            final q = Question.fromJson(Map<String, dynamic>.from(raw));
            if (QuestionValidator.isValid(q) && seenIds.add(q.id)) {
              questions.add(q);
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Error loading all Current Affairs questions: $e');
    }

    _cachedQuestions = questions;
    return questions;
  }

  /// Filters Current Affairs questions by month
  static Future<List<Question>> loadQuestionsByMonth(String month) async {
    final all = await loadAllQuestions();
    final normMonth = month.trim().toLowerCase();
    if (normMonth.isEmpty || normMonth == 'all') return all;

    final monthKey = normMonth.split(' ').first;

    return all.where((q) {
      final combined = '${q.examSource} ${q.explanation} ${q.question} ${q.subTopic}'.toLowerCase();
      return combined.contains(normMonth) || combined.contains(monthKey);
    }).toList();
  }

  /// Filters Current Affairs questions by category
  static Future<List<Question>> loadQuestionsByCategory(String category) async {
    final all = await loadAllQuestions();
    final normCat = category.trim().toLowerCase();
    if (normCat.isEmpty || normCat == 'all') return all;

    return all.where((q) {
      final qSub = q.subTopic.trim().toLowerCase();
      return qSub == normCat || qSub.contains(normCat) || normCat.contains(qSub);
    }).toList();
  }

  /// Calculates statistics for Current Affairs progress
  static Future<CurrentAffairsStats> getStats() async {
    final all = await loadAllQuestions();
    final examHistory = await LocalStorageService.loadExamHistory();

    int totalAttempted = 0;
    int totalCorrect = 0;
    int totalIncorrect = 0;

    for (final h in examHistory) {
      if (h.isPracticeRetry) continue;

      if (h.subject == 'Current Affairs' || h.subject == 'સામાન્ય વર્તમાન પ્રવાહો') {
        totalAttempted += h.totalQuestions;
        totalCorrect += h.correct;
        totalIncorrect += h.wrong;
      } else if (h.questions.isNotEmpty) {
        for (int i = 0; i < h.questions.length; i++) {
          final q = h.questions[i];
          final normSubj = SubjectJsonMap.normalizeSubjectName(q.subject);
          if (normSubj == 'સામાન્ય વર્તમાન પ્રવાહો') {
            final sel = i < h.selectedAnswers.length ? h.selectedAnswers[i] : null;
            final msqSel = i < h.selectedMSQAnswers.length ? h.selectedMSQAnswers[i] : <int>[];
            final isNotAnswered = q.isMSQ ? msqSel.isEmpty : sel == null;
            if (isNotAnswered) continue;

            final isCorrect = AnswerChecker.isCorrect(
              isMSQ: q.isMSQ,
              selectedAnswer: sel,
              selectedAnswers: msqSel,
              correctAnswer: q.correctAnswer,
              correctAnswers: q.correctAnswers,
            );

            totalAttempted++;
            if (isCorrect) {
              totalCorrect++;
            } else {
              totalIncorrect++;
            }
          }
        }
      }
    }

    final attemptedCount = totalAttempted.clamp(0, all.length);
    final unattemptedCount = (all.length - attemptedCount).clamp(0, all.length);

    final Map<String, int> monthCounts = {};
    for (final m in availableMonths) {
      final count = (await loadQuestionsByMonth(m)).length;
      monthCounts[m] = count;
    }

    final Map<String, int> categoryCounts = {};
    for (final c in availableCategories) {
      final count = (await loadQuestionsByCategory(c)).length;
      categoryCounts[c] = count;
    }

    return CurrentAffairsStats(
      totalQuestions: all.length,
      attemptedQuestions: attemptedCount,
      unattemptedQuestions: unattemptedCount,
      correctAnswers: totalCorrect,
      incorrectAnswers: totalIncorrect,
      monthQuestionCounts: monthCounts,
      categoryQuestionCounts: categoryCounts,
    );
  }

  /// Checks for remote manifest updates, downloads, verifies SHA-256, and activates
  static Future<bool> checkAndApplyRemoteUpdate({String? remoteUrl}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final url = remoteUrl ?? AppConfig.updateManifestUrl;

      final res = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return false;

      final decoded = json.decode(res.body);
      if (decoded is! Map<String, dynamic>) return false;

      // Extract Current Affairs manifest if present in version.json payload
      Map<String, dynamic>? caManifestMap;
      if (decoded.containsKey('current_affairs_manifest')) {
        caManifestMap = decoded['current_affairs_manifest'] as Map<String, dynamic>?;
      } else if (decoded.containsKey('files') && decoded.containsKey('content_version')) {
        caManifestMap = decoded;
      }

      if (caManifestMap == null) return false;

      final remoteManifest = CurrentAffairsManifest.fromJson(caManifestMap);
      final localManifest = await loadManifest();

      if (remoteManifest.contentVersion <= localManifest.contentVersion) {
        // Up to date
        await prefs.setInt(_caLastSyncTimeKey, DateTime.now().millisecondsSinceEpoch);
        return false;
      }

      debugPrint('New Current Affairs content version available: ${remoteManifest.contentVersion}');

      final docDir = await getApplicationDocumentsDirectory();
      final tempDir = Directory('${docDir.path}/temp_ca_update');
      final activeDir = Directory('${docDir.path}/updated_content/current_affairs');
      final backupDir = Directory('${docDir.path}/backup_ca_update');

      if (await tempDir.exists()) await tempDir.delete(recursive: true);
      await tempDir.create(recursive: true);

      // Download each file listed in remote manifest
      bool allFilesValid = true;

      for (final item in remoteManifest.files) {
        final fileUrl = decoded['baseUrl'] != null
            ? '${decoded['baseUrl']}/${item.filename}'
            : 'https://raw.githubusercontent.com/gamecard600-lang/hammesh_aae/main/assets/questions/current_affairs/${item.filename}';

        final fileRes = await http.get(Uri.parse(fileUrl)).timeout(const Duration(seconds: 15));
        if (fileRes.statusCode != 200) {
          allFilesValid = false;
          break;
        }

        // SHA-256 Checksum Verification
        if (item.sha256.isNotEmpty) {
          final computedHash = sha256.convert(fileRes.bodyBytes).toString().toLowerCase();
          if (computedHash != item.sha256.toLowerCase()) {
            debugPrint('SHA-256 mismatch for ${item.filename}! Expected: ${item.sha256}, Got: $computedHash');
            allFilesValid = false;
            break;
          }
        }

        // Schema validation
        final fileDecoded = json.decode(fileRes.body);
        if (fileDecoded is! List || fileDecoded.isEmpty) {
          allFilesValid = false;
          break;
        }

        final tempFile = File('${tempDir.path}/${item.filename}');
        await tempFile.writeAsBytes(fileRes.bodyBytes);
      }

      if (!allFilesValid) {
        if (await tempDir.exists()) await tempDir.delete(recursive: true);
        debugPrint('Current Affairs remote update validation failed! Rollback initiated.');
        return false;
      }

      // Write updated manifest to temp
      final tempManifestFile = File('${tempDir.path}/manifest.json');
      await tempManifestFile.writeAsString(jsonEncode(remoteManifest.toJson()));

      // Atomic directory activation with backup
      if (await activeDir.exists()) {
        if (await backupDir.exists()) await backupDir.delete(recursive: true);
        await _copyDirectory(activeDir, backupDir);
      } else {
        await activeDir.create(recursive: true);
      }

      await _copyDirectory(tempDir, activeDir);
      if (await tempDir.exists()) await tempDir.delete(recursive: true);

      await prefs.setInt(_caVersionKey, remoteManifest.contentVersion);
      await prefs.setInt(_caLastSyncTimeKey, DateTime.now().millisecondsSinceEpoch);

      clearCache();
      await loadAllQuestions(forceReload: true);

      debugPrint('Current Affairs updated successfully to version ${remoteManifest.contentVersion}');
      return true;
    } catch (e) {
      debugPrint('Error updating Current Affairs remotely: $e');
      return false;
    }
  }

  static Future<void> _copyDirectory(Directory source, Directory destination) async {
    await destination.create(recursive: true);
    await for (var entity in source.list(recursive: false)) {
      if (entity is Directory) {
        var newDirectory = Directory('${destination.path}/${entity.path.split(Platform.pathSeparator).last}');
        await _copyDirectory(entity, newDirectory);
      } else if (entity is File) {
        await entity.copy('${destination.path}/${entity.path.split(Platform.pathSeparator).last}');
      }
    }
  }

  static Future<int> getLocalVersion() async {
    final manifest = await loadManifest();
    return manifest.contentVersion;
  }

  static Future<DateTime?> getLastSyncDate() async {
    final prefs = await SharedPreferences.getInstance();
    final ms = prefs.getInt(_caLastSyncTimeKey);
    if (ms == null || ms == 0) return null;
    return DateTime.fromMillisecondsSinceEpoch(ms);
  }
}
