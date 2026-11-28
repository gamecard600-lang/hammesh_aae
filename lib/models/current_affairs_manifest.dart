class CurrentAffairsFileItem {
  final String filename;
  final int fileVersion;
  final int sizeBytes;
  final String sha256;
  final int questionCount;
  final String monthLabel;
  final String monthGujarati;
  final String coveredFrom;
  final String coveredUntil;

  const CurrentAffairsFileItem({
    required this.filename,
    required this.fileVersion,
    required this.sizeBytes,
    required this.sha256,
    required this.questionCount,
    required this.monthLabel,
    required this.monthGujarati,
    required this.coveredFrom,
    required this.coveredUntil,
  });

  factory CurrentAffairsFileItem.fromJson(Map<String, dynamic> json) {
    return CurrentAffairsFileItem(
      filename: json['filename']?.toString() ?? '',
      fileVersion: json['file_version'] is num ? (json['file_version'] as num).toInt() : 1,
      sizeBytes: json['size_bytes'] is num ? (json['size_bytes'] as num).toInt() : 0,
      sha256: json['sha256']?.toString() ?? '',
      questionCount: json['question_count'] is num ? (json['question_count'] as num).toInt() : 0,
      monthLabel: json['month_label']?.toString() ?? '',
      monthGujarati: json['month_gujarati']?.toString() ?? '',
      coveredFrom: json['covered_from']?.toString() ?? '',
      coveredUntil: json['covered_until']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'filename': filename,
      'file_version': fileVersion,
      'size_bytes': sizeBytes,
      'sha256': sha256,
      'question_count': questionCount,
      'month_label': monthLabel,
      'month_gujarati': monthGujarati,
      'covered_from': coveredFrom,
      'covered_until': coveredUntil,
    };
  }
}

class CurrentAffairsManifest {
  final int contentVersion;
  final int schemaVersion;
  final String lastUpdated;
  final String coveredFrom;
  final String coveredUntil;
  final int totalQuestions;
  final List<CurrentAffairsFileItem> files;

  const CurrentAffairsManifest({
    required this.contentVersion,
    required this.schemaVersion,
    required this.lastUpdated,
    required this.coveredFrom,
    required this.coveredUntil,
    required this.totalQuestions,
    required this.files,
  });

  factory CurrentAffairsManifest.fromJson(Map<String, dynamic> json) {
    final rawFiles = json['files'];
    final List<CurrentAffairsFileItem> fileList = rawFiles is List
        ? rawFiles
            .whereType<Map>()
            .map((e) => CurrentAffairsFileItem.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : [];

    return CurrentAffairsManifest(
      contentVersion: json['content_version'] is num ? (json['content_version'] as num).toInt() : 1,
      schemaVersion: json['schema_version'] is num ? (json['schema_version'] as num).toInt() : 1,
      lastUpdated: json['last_updated']?.toString() ?? '',
      coveredFrom: json['covered_from']?.toString() ?? '',
      coveredUntil: json['covered_until']?.toString() ?? '',
      totalQuestions: json['total_questions'] is num ? (json['total_questions'] as num).toInt() : 0,
      files: fileList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'content_version': contentVersion,
      'schema_version': schemaVersion,
      'last_updated': lastUpdated,
      'covered_from': coveredFrom,
      'covered_until': coveredUntil,
      'total_questions': totalQuestions,
      'files': files.map((f) => f.toJson()).toList(),
    };
  }
}
