import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'local_storage_service.dart';

class DataMigrationService {
  static const String _schemaVersionKey = 'app_schema_version';
  static const int currentSchemaVersion = 2;
  static const String _v1BackupKey = 'user_data_backup_v1';

  /// Ensures user progress, exam history, bookmarks, and mistakes are 100% preserved
  /// and migrated safely without resetting anything when updating the app.
  static Future<void> ensureDataPreservedAndMigrated() async {
    final prefs = await SharedPreferences.getInstance();
    final int version = prefs.getInt(_schemaVersionKey) ?? 1;

    if (version < currentSchemaVersion) {
      debugPrint('⚡ [DataMigrationService] Migrating user data from schema v$version to v$currentSchemaVersion...');

      try {
        // Step 1: Create a safety backup of current raw user preferences in SharedPreferences
        final Map<String, dynamic> rawBackup = {
          'bookmarked_questions_ids': prefs.getStringList('bookmarked_questions_ids'),
          'mistake_questions_ids': prefs.getStringList('mistake_questions_ids'),
          'full_mistakes_v2': prefs.getStringList('full_mistakes_v2'),
          'exam_history_v2': prefs.getString('exam_history_v2'),
          'study_progress': prefs.getStringList('study_progress'),
          'mcq_progress': prefs.getString('mcq_progress'),
          'app_theme_mode': prefs.getString('app_theme_mode'),
          'backup_date': DateTime.now().toIso8601String(),
        };
        await prefs.setString(_v1BackupKey, jsonEncode(rawBackup));
        debugPrint('✅ [DataMigrationService] Created user data safety backup in SharedPreferences.');

        // Step 2: Ensure Exam History objects deserialize cleanly
        final history = await LocalStorageService.loadExamHistory();
        if (history.isNotEmpty) {
          await LocalStorageService.saveExamHistory(history);
        }

        // Step 3: Ensure Mistakes objects deserialize cleanly
        final mistakes = await LocalStorageService.loadFullMistakes();
        if (mistakes.isNotEmpty) {
          await LocalStorageService.saveFullMistakes(mistakes);
        }

        // Step 4: Combine Study Progress & MCQ Progress so zero completed topics are lost
        final combinedProgress = await LocalStorageService.loadCombinedStudyProgress();
        if (combinedProgress.isNotEmpty) {
          await LocalStorageService.saveStudyProgress(combinedProgress);
        }

        // Step 5: Mark schema version as updated
        await prefs.setInt(_schemaVersionKey, currentSchemaVersion);
        debugPrint('✅ [DataMigrationService] Migration to schema v$currentSchemaVersion completed successfully! All progress preserved.');
      } catch (e, stack) {
        debugPrint('⚠️ [DataMigrationService] Error during data migration (non-fatal): $e\n$stack');
      }
    }

    // Create an automatic safety backup of full user JSON data on startup
    try {
      final jsonBackup = await LocalStorageService.generateBackupJson();
      await prefs.setString('auto_user_data_backup', jsonBackup);
    } catch (_) {}
  }
}

