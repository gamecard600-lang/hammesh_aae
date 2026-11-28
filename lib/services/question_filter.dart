import '../models/question.dart';

bool _isCurrentAffairs(String s) {
  final lower = s.trim().toLowerCase();
  return lower.contains('current affairs') ||
      lower.contains('વર્તમાન પ્રવાહો') ||
      lower.contains('સામાન્ય વર્તમાન');
}

bool _isConstitution(String s) {
  final lower = s.trim().toLowerCase();
  return lower.contains('constitution') || lower.contains('બંધારણ');
}

bool _isSubjectMatch(String subj1, String subj2) {
  final s1 = subj1.trim().toLowerCase();
  final s2 = subj2.trim().toLowerCase();

  if (s1 == s2) return true;
  if (_isCurrentAffairs(s1) && _isCurrentAffairs(s2)) return true;
  if (_isConstitution(s1) && _isConstitution(s2)) return true;

  return s1.contains(s2) || s2.contains(s1);
}

String _cleanTopicName(String topic) {
  var s = topic.trim().toLowerCase();
  // Remove parenthetical text e.g. "(૨૬ મે ૨૦૨૬ થી ૨૬ નવેમ્બર ૨૦૨૬)"
  s = s.replaceAll(RegExp(r'\([^)]*\)|\[[^\]]*\]|\{[^}]*\}'), '');
  // Remove common filler words
  s = s.replaceAll('મુખ્ય', '');
  s = s.replaceAll('વર્તમાન પ્રવાહો', '');
  s = s.replaceAll('current affairs', '');
  s = s.replaceAll(RegExp(r'[^a-zA-Z0-9\u0A80-\u0AFF]'), ' '); // Retain Gujarati Unicode \u0A80-\u0AFF
  final tokens = s.split(RegExp(r'\s+')).where((e) => e.isNotEmpty);
  return tokens.join(' ');
}

List<Question> getRelatedQuestions({
  required List<Question> questions,
  required String subject,
  required String topic,
}) {
  final trimmedSubject = subject.trim().toLowerCase();
  final trimmedTopic = topic.trim().toLowerCase();

  // 1. Filter by Subject Match
  final subjectQuestions = questions.where((q) {
    return _isSubjectMatch(q.subject, trimmedSubject);
  }).toList();

  if (subjectQuestions.isEmpty) {
    return [];
  }

  // 2. Exact match on subTopic
  final exactMatches = subjectQuestions.where((q) {
    final qSub = q.subTopic.trim().toLowerCase();
    return qSub == trimmedTopic;
  }).toList();

  if (exactMatches.isNotEmpty) {
    return exactMatches;
  }

  // 3. Cleaned / Token / Contains match
  final cleanTarget = _cleanTopicName(trimmedTopic);

  final matched = subjectQuestions.where((q) {
    final qSub = q.subTopic.trim().toLowerCase();

    if (qSub.isNotEmpty && (qSub.contains(trimmedTopic) || trimmedTopic.contains(qSub))) {
      return true;
    }

    final cleanQSub = _cleanTopicName(qSub);

    if (cleanTarget.isNotEmpty) {
      if (cleanQSub.isNotEmpty &&
          (cleanQSub == cleanTarget ||
              cleanQSub.contains(cleanTarget) ||
              cleanTarget.contains(cleanQSub))) {
        return true;
      }
    }

    return false;
  }).toList();

  if (matched.isNotEmpty) {
    return matched;
  }

  // 4. Fallback for Current Affairs or general subjects if no specific topic match: return subject questions
  if (_isCurrentAffairs(trimmedSubject)) {
    return subjectQuestions;
  }

  return [];
}
