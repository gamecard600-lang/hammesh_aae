import '../utils/math_formatter.dart';

class Question {
  final int id;
  final String subject;
  final String subTopic;
  final String question;
  final String gujaratiQuestion;
  final List<String> options;
  final int correctAnswer;
  final List<int> correctAnswers;
  final bool isMSQ;
  final String explanation;
  final String? examSource;
  final String? officialPdfRef;
  final String? officialAnswerKeyRef;
  final String? originalQuestionNo;

  const Question({
    required this.id,
    required this.subject,
    required this.subTopic,
    required this.question,
    required this.gujaratiQuestion,
    required this.options,
    required this.correctAnswer,
    required this.correctAnswers,
    required this.isMSQ,
    required this.explanation,
    this.examSource,
    this.officialPdfRef,
    this.officialAnswerKeyRef,
    this.originalQuestionNo,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    final rawAnswers = json['correctAnswers'];
    final List<int> correctAnswers = rawAnswers is List
        ? rawAnswers.map((e) => e is num ? e.toInt() : int.tryParse(e.toString())).whereType<int>().toList()
        : <int>[];

    final rawCA = json['correctAnswer'] ?? json['correctAnswerIndex'];
    final int? fallback = rawCA is num ? rawCA.toInt() : (rawCA != null ? int.tryParse(rawCA.toString()) : null);
    if (correctAnswers.isEmpty && fallback != null) correctAnswers.add(fallback);

    final bool isMSQ = json['isMSQ'] == true || correctAnswers.length > 1;

    String exp = (json['explanation']?.toString() ?? '').trim();
    String? src = (json['examSource'] ?? json['exam_source'] ?? json['pyqReference'] ?? json['source'] ?? json['sourceLabel'])?.toString().trim();
    if (src != null && src.isEmpty) src = null;

    // Extract exam source from explanation if not explicitly set in json
    if (src == null || src.isEmpty) {
      final citeMatch = RegExp(r'(?:📌\s*)?\[(?:Exam Source / PYQ Reference:?\s*\[?|cite:\s*)([^\]]+)\]\]?', caseSensitive: false).firstMatch(exp);
      if (citeMatch != null) {
        final extracted = citeMatch.group(1)!.trim();
        if (extracted.isNotEmpty && extracted != '1' && extracted != '2' && extracted != '3' && extracted != '4' && extracted != '5' && extracted != '6' && extracted != '7' && extracted != '8' && extracted != '9' && extracted != '10') {
          src = extracted;
        }
      }
    }

    // Strip trailing [Exam Source / PYQ Reference: ...] line from explanation to prevent duplicate display at bottom
    exp = exp.replaceAll(RegExp(r'(?:📌\s*)?\[Exam Source / PYQ Reference:?\s*\[?[^\]]+\]\]?', caseSensitive: false), '').trim();

    // Check if json explicitly flagged isPYQ
    final bool explicitPyq = json['isPYQ'] == true || json['is_pyq'] == true;

    final rawId = json['id'];
    final int parsedId = rawId is num ? rawId.toInt() : (int.tryParse(rawId?.toString() ?? '0') ?? 0);

    final String qText = MathFormatter.format((json['question']?.toString() ?? '').trim());
    final String gqText = MathFormatter.format((json['gujaratiQuestion']?.toString() ?? '').trim());
    final String formattedExp = MathFormatter.format(exp);

    return Question(
      id: parsedId,
      subject: (json['subject']?.toString() ?? '').trim(),
      subTopic: (json['subTopic'] ?? json['topic'])?.toString().trim() ?? '',
      question: qText,
      gujaratiQuestion: gqText.isNotEmpty ? gqText : qText,
      options: json['options'] is List
          ? (json['options'] as List)
              .map<String>((e) {
                final s = e?.toString().trim() ?? '';
                return s.isEmpty ? 'N/A' : MathFormatter.format(s);
              })
              .toList()
          : [],
      correctAnswer: fallback ?? (correctAnswers.isNotEmpty ? correctAnswers.first : 0),
      correctAnswers: correctAnswers,
      isMSQ: isMSQ,
      explanation: formattedExp,
      examSource: src ?? (explicitPyq ? 'GSSSB AAE Genuine PYQ' : null),
      officialPdfRef: json['officialPdfRef']?.toString().trim(),
      officialAnswerKeyRef: json['officialAnswerKeyRef']?.toString().trim(),
      originalQuestionNo: json['originalQuestionNo']?.toString().trim(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'subject': subject,
      'subTopic': subTopic,
      'question': question,
      'gujaratiQuestion': gujaratiQuestion,
      'options': options,
      'correctAnswer': correctAnswer,
      'correctAnswers': correctAnswers,
      'isMSQ': isMSQ,
      'explanation': explanation,
      if (examSource != null && examSource!.isNotEmpty) 'examSource': examSource,
      if (officialPdfRef != null && officialPdfRef!.isNotEmpty) 'officialPdfRef': officialPdfRef,
      if (officialAnswerKeyRef != null && officialAnswerKeyRef!.isNotEmpty) 'officialAnswerKeyRef': officialAnswerKeyRef,
      if (originalQuestionNo != null && originalQuestionNo!.isNotEmpty) 'originalQuestionNo': originalQuestionNo,
    };
  }

  /// Identifies if a question is explicitly a Previous Year Question (PYQ)
  bool get isPYQ => examSource != null && examSource!.isNotEmpty;

  /// Identifies if a question is an Expected / High Probability question
  bool get isExpected {
    final text = '$question $gujaratiQuestion $explanation $subTopic'.toLowerCase();
    return !isPYQ && (text.contains('expected') ||
        text.contains('predicted') ||
        text.contains('high yield') ||
        text.contains('high probability'));
  }

  /// Identifies if a question is a Previous Year Question (PYQ) or High Difficulty / Conceptual
  bool get isHardOrPYQ {
    final bool isComplex = isMSQ ||
        explanation.length > 40 ||
        options.any((opt) => RegExp(r'\d+').hasMatch(opt));

    return isPYQ || isComplex;
  }

  static final List<RegExp> _verifiedSourcePatterns = [
    RegExp(r'GWSSB\s+AAE\s+Mechanical\s+2021', caseSensitive: false),
    RegExp(r'GSSSB\s+AAE\s+Mechanical\s+2023', caseSensitive: false),
    RegExp(r'GSSSB\s+AAE\s+(?:2020|2023|2024)', caseSensitive: false),
    RegExp(r'GIDC\s+Additional\s+Assistant\s+Engineer\s+2022', caseSensitive: false),
    RegExp(r'GSECL\s+Junior\s+Engineer\s+Mechanical\s+2020', caseSensitive: false),
    RegExp(r'DRDO\s+STA\s+2021', caseSensitive: false),
    RegExp(r'ISRO\s+TA\s+2022', caseSensitive: false),
    RegExp(r'GMC\s+AE\s+2022', caseSensitive: false),
    RegExp(r'GPSC\s+AE\s+Mechanical\s+(?:2021|2022)', caseSensitive: false),
    RegExp(r'GPSC\s+AE\s+(?:2021|2022)', caseSensitive: false),
    RegExp(r'SSC\s+JE\s+Mechanical\s+(?:2019|2020|2021|2022|2023|2024)', caseSensitive: false),
    RegExp(r'SSC\s+JE\s+(?:2019|2020|2021|2022|2023|2024)', caseSensitive: false),
    RegExp(r'RRB\s+JE\s+Mechanical\s+(?:2018|2019|2024|2025)', caseSensitive: false),
    RegExp(r'RRB\s+JE\s+(?:2018|2019|2024|2025)', caseSensitive: false),
    RegExp(r'PGVCL\s+JE\s+2021', caseSensitive: false),
    RegExp(r'GETCO\s+JE\s+2021', caseSensitive: false),
  ];

  /// Checks if a question belongs to Model/Expected/2026 Future Exam Papers
  bool get isExpectedQuestion {
    final src = (examSource ?? '').toLowerCase();
    final exp = explanation.toLowerCase();
    final qText = question.toLowerCase();

    if (src.contains('2026') ||
        src.contains('model') ||
        src.contains('expected') ||
        exp.contains('model paper') ||
        exp.contains('7-dec-2026') ||
        qText.contains('7-dec-2026')) {
      return true;
    }
    return isExpected;
  }

  /// Checks if question has independently verified original-paper evidence
  bool get isVerifiedPyq {
    if (isExpectedQuestion) return false;
    if (!isPYQ || examSource == null || examSource!.isEmpty) return false;
    final exp = explanation.toLowerCase();
    if (exp.contains('expected mcq') || exp.contains('expected')) return false;
    final src = examSource!.toLowerCase();
    if (src.contains('gidc') || src.contains('gsecl')) return false;
    return _verifiedSourcePatterns.any((pattern) => pattern.hasMatch(examSource!));
  }

  /// Checks if question is a PYQ without independently verified original-paper evidence
  bool get isUnverifiedPyq {
    if (isExpectedQuestion) return false;
    return isPYQ && !isVerifiedPyq;
  }

  /// Label for UI verification display
  String get pyqVerificationLabel {
    if (isExpectedQuestion) return '🎯 Model / Expected';
    return '🏛️ PYQ Question';
  }
}

enum PyqVerificationStatus {
  verifiedPyq,
  unverifiedPyq,
  expectedModel,
}

