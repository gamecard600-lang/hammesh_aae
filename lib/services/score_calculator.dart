import '../config/app_config.dart';

class ScoreResult {
  final int totalQuestions;
  final int correct;
  final int wrong;
  final int unattempted;
  final double positiveMarksPerQuestion;
  final double negativeMarkValue;
  final bool applyNegativeMarking;

  final double positiveMarks;
  final double negativeMarks;
  final double finalScore;
  final double maxMarks;
  final double netPercentage;
  final double grossPercentage;
  final double accuracy;
  final String grade;
  final bool isCutoffPassed;
  final double targetCutoffPercentage;

  const ScoreResult({
    required this.totalQuestions,
    required this.correct,
    required this.wrong,
    required this.unattempted,
    required this.positiveMarksPerQuestion,
    required this.negativeMarkValue,
    required this.applyNegativeMarking,
    required this.positiveMarks,
    required this.negativeMarks,
    required this.finalScore,
    required this.maxMarks,
    required this.netPercentage,
    required this.grossPercentage,
    required this.accuracy,
    required this.grade,
    required this.isCutoffPassed,
    required this.targetCutoffPercentage,
  });

  /// Consistency check: Correct + Wrong + Unattempted == Total Questions
  bool get isValid => (correct + wrong + unattempted) == totalQuestions;

  String get scoreFormatted => '${finalScore.toStringAsFixed(2)} / ${maxMarks.toStringAsFixed(0)}';
  String get netPercentageFormatted => '${netPercentage.toStringAsFixed(2)}%';
  String get accuracyFormatted => '${accuracy.toStringAsFixed(2)}%';
}

class ScoreCalculator {
  /// Primary centralized score & net percentage calculator
  static ScoreResult calculate({
    required int totalQuestions,
    required int correct,
    required int wrong,
    required int unattempted,
    double positiveMarksPerQuestion = 1.0,
    double negativeMarkValue = 0.25,
    bool applyNegativeMarking = true,
    double? targetCutoffPercentage,
  }) {
    final cutoff = targetCutoffPercentage ?? AppConfig.gsssbTargetCutoffPercentage;

    final positive = correct * positiveMarksPerQuestion;
    final negative = applyNegativeMarking ? (wrong * negativeMarkValue) : 0.0;
    final netScore = positive - negative;
    final maxMarks = totalQuestions * positiveMarksPerQuestion;

    final netPct = maxMarks > 0 ? (netScore / maxMarks) * 100.0 : 0.0;
    final grossPct = maxMarks > 0 ? (positive / maxMarks) * 100.0 : 0.0;

    final attempted = correct + wrong;
    final acc = attempted > 0 ? (correct / attempted) * 100.0 : 0.0;

    String grade = 'A';
    if (netPct < 50.0) {
      grade = 'C';
    } else if (netPct < 75.0) {
      grade = 'B';
    }

    final passed = netPct >= cutoff;

    return ScoreResult(
      totalQuestions: totalQuestions,
      correct: correct,
      wrong: wrong,
      unattempted: unattempted,
      positiveMarksPerQuestion: positiveMarksPerQuestion,
      negativeMarkValue: negativeMarkValue,
      applyNegativeMarking: applyNegativeMarking,
      positiveMarks: positive,
      negativeMarks: negative,
      finalScore: netScore,
      maxMarks: maxMarks,
      netPercentage: netPct,
      grossPercentage: grossPct,
      accuracy: acc,
      grade: grade,
      isCutoffPassed: passed,
      targetCutoffPercentage: cutoff,
    );
  }

  /// Backward-compatible helper methods
  static double calculateScore({
    required int totalQuestions,
    required int correct,
    required int wrong,
    required int skipped,
    double marksPerQuestion = 1.0,
    double negativeMarking = 0.25,
    bool applyNegativeMarking = true,
  }) {
    return calculate(
      totalQuestions: totalQuestions,
      correct: correct,
      wrong: wrong,
      unattempted: skipped,
      positiveMarksPerQuestion: marksPerQuestion,
      negativeMarkValue: negativeMarking,
      applyNegativeMarking: applyNegativeMarking,
    ).finalScore;
  }

  static double percentage({
    required double score,
    required int totalQuestions,
    double marksPerQuestion = 1.0,
  }) {
    final totalMarks = totalQuestions * marksPerQuestion;
    if (totalMarks <= 0) return 0.0;
    return (score / totalMarks) * 100.0;
  }
}
