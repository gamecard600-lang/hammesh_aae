import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hammesh_aae/services/local_storage_service.dart';
import 'package:hammesh_aae/services/data_migration_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Data Migration & Persistence Verification Tests', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({
        'bookmarked_questions_ids': ['1001', '1002'],
        'mistake_questions_ids': ['1001'],
        'study_progress': [
          '{"subject":"Thermodynamics","topic":"Thermodynamic Systems & Control Volume","completed":true,"progress":100}'
        ],
        'app_schema_version': 1,
      });
    });

    test('DataMigrationService preserves all user progress and creates safety backup', () async {
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('app_schema_version'), equals(1));

      // Run migration
      await DataMigrationService.ensureDataPreservedAndMigrated();

      // Check schema version updated to 2
      expect(prefs.getInt('app_schema_version'), equals(2));

      // Check safety backup created
      final backup = prefs.getString('user_data_backup_v1');
      expect(backup, isNotNull);
      expect(backup!.contains('bookmarked_questions_ids'), isTrue);

      // Check user bookmarks and progress are preserved
      final bookmarks = await LocalStorageService.loadBookmarks();
      expect(bookmarks, contains(1001));
      expect(bookmarks, contains(1002));

      final progress = await LocalStorageService.loadCombinedStudyProgress();
      expect(progress.any((p) => p.subject == 'Thermodynamics' && p.completed), isTrue);
    });
  });
}
