import 'question.dart';

enum PyqSourceType {
  originalPyq,
  translatedPyq,
  practiceQuestion,
}

class PyqPaper {
  final String id;
  final String title;
  final String examName;
  final int year;
  final String advertisementNo;
  final int totalQuestions;
  final String category; // 'GSSSB', 'GWSSB', 'GPSC', 'SSC_JE', 'GATE_RRB'
  final List<Question> questions;

  const PyqPaper({
    required this.id,
    required this.title,
    required this.examName,
    required this.year,
    required this.advertisementNo,
    required this.totalQuestions,
    required this.category,
    required this.questions,
  });

  factory PyqPaper.fromJson(Map<String, dynamic> json) {
    List<Question> qList = [];
    if (json['questions'] is List) {
      qList = (json['questions'] as List)
          .map((e) => Question.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }

    return PyqPaper(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] as String? ?? '').trim(),
      examName: (json['examName'] as String? ?? '').trim(),
      year: (json['year'] as num?)?.toInt() ?? 2024,
      advertisementNo: (json['advertisementNo'] as String? ?? '').trim(),
      totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? qList.length,
      category: (json['category'] as String? ?? 'GSSSB').trim(),
      questions: qList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'examName': examName,
      'year': year,
      'advertisementNo': advertisementNo,
      'totalQuestions': totalQuestions,
      'category': category,
      'questions': questions.map((q) => q.toJson()).toList(),
    };
  }

  /// Returns true if paper is a Model / Expected / Future 2026 Paper
  bool get isModelOrExpected {
    if (year == 2026) return true;
    final lowerTitle = title.toLowerCase();
    final lowerAdvt = advertisementNo.toLowerCase();
    return lowerTitle.contains('2026') ||
        lowerTitle.contains('model') ||
        lowerTitle.contains('carbon copy') ||
        lowerTitle.contains('master exam paper') ||
        lowerTitle.contains('part-b technical exam paper') ||
        lowerTitle.contains('expected') ||
        lowerAdvt.contains('2026-27') ||
        lowerAdvt.contains('model');
  }

  /// Returns true if paper is a genuine previous-year question paper
  bool get isGenuinePyqPaper => !isModelOrExpected;

  /// Verified PYQs in this paper
  List<Question> get verifiedPyqs =>
      questions.where((q) => q.isVerifiedPyq).toList();

  /// Unverified PYQs in this paper
  List<Question> get unverifiedPyqs =>
      questions.where((q) => q.isUnverifiedPyq).toList();

  /// Expected / Model questions in this paper
  List<Question> get expectedQuestions =>
      questions.where((q) => q.isExpectedQuestion).toList();

  /// Verification badge text for UI
  String get verificationBadgeLabel {
    if (isModelOrExpected) {
      return 'Model Paper (2026)';
    }
    return '${questions.length} PYQs';
  }
}

