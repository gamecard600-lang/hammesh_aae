import 'package:flutter/material.dart';
import '../models/mistake.dart';
import '../models/question.dart';
import '../models/practice_mode.dart';
import '../services/analytics_service.dart';
import '../services/local_storage_service.dart';
import '../services/mistake_service.dart';
import 'question_practice_screen.dart';

class WeakPointsScreen extends StatefulWidget {
  const WeakPointsScreen({super.key});

  @override
  State<WeakPointsScreen> createState() => _WeakPointsScreenState();
}

class _WeakPointsScreenState extends State<WeakPointsScreen> {
  List<TopicAccuracy> _weakTopics = [];
  List<Mistake> _repeatedMistakes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final history = await LocalStorageService.loadExamHistory();
    final mistakes = await MistakeService.loadMistakes();

    final topicAccuracies = AnalyticsService.calculateTopicAccuracies(history);
    final genuineWeak = topicAccuracies.where((t) => !t.insufficientData && t.isWeak).toList();
    final repeated = mistakes.where((m) => m.wrongCount > 1).toList();

    if (mounted) {
      setState(() {
        _weakTopics = genuineWeak;
        _repeatedMistakes = repeated;
        _isLoading = false;
      });
    }
  }

  Question _toQuestion(Mistake m) {
    return Question(
      id: m.questionId,
      subject: m.subject,
      subTopic: m.subTopic,
      question: m.question,
      gujaratiQuestion: m.gujaratiQuestion,
      options: m.options,
      correctAnswer: m.correctAnswer,
      correctAnswers: m.correctAnswers,
      isMSQ: m.isMSQ,
      explanation: m.explanation,
    );
  }

  void _startRepeatedMistakesPractice() {
    if (_repeatedMistakes.isEmpty) return;
    final questions = _repeatedMistakes.map((m) => _toQuestion(m)).toList();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuestionPracticeScreen(
          questions: questions,
          subject: 'Repeated Mistakes',
          subTopic: '૧ કરતાં વધુ વાર ખોટા પડેલા MCQs',
          config: PracticeConfig.mistakePractice,
        ),
      ),
    ).then((_) => _loadData());
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('🎯 મારા નબળા મુદ્દાઓ (My Weak Points)'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // 1. Weak Topics Section
                  _buildSectionHeader('⚠️ મારા નબળા વિષયો (Weak Topics)'),
                  const SizedBox(height: 10),
                  if (_weakTopics.isEmpty)
                    Card(
                      color: isDark ? const Color(0xFF1E293B) : Colors.amber.shade50.withValues(alpha: 0.6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: const Padding(
                        padding: EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline, color: Colors.orange, size: 28),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'તમારો કોઈ નબળો વિષય નોંધાયેલ નથી!\n(પૂરતો ડેટા નથી — Weak Topics જોવા માટે ઓછામાં ઓછા 5 પ્રશ્નો ઉકેલો)',
                                style: TextStyle(fontSize: 13, height: 1.4),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ..._weakTopics.map((t) => Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: const Icon(Icons.warning_amber_rounded, color: Colors.redAccent),
                            title: Text('${t.subject} - ${t.subTopic}'),
                            subtitle: Text('પ્રયાસ: ${t.totalAttempts} | સાચા: ${t.correctCount} | ખોટા: ${t.wrongCount} | Acc: ${t.accuracyPercentage.toStringAsFixed(1)}%'),
                            trailing: Text(
                              'Net: ${t.netPercentage.toStringAsFixed(2)}%',
                              style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 13.5),
                            ),
                          ),
                        )),

                  const SizedBox(height: 24),

                  // 2. Repeated Mistakes Section
                  _buildSectionHeader('🚨 ૧ કરતાં વધુ વાર ખોટા પડેલા MCQs (${_repeatedMistakes.length})'),
                  const SizedBox(height: 8),
                  const Text(
                    'અહીં માત્ર એવા જ પ્રશ્નો દર્શાવેલ છે જે તમે એક કરતાં વધારે વાર ખોટા આપ્યા છે.',
                    style: TextStyle(fontSize: 12.5, color: Colors.grey),
                  ),
                  const SizedBox(height: 12),

                  if (_repeatedMistakes.isNotEmpty) ...[
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _startRepeatedMistakesPractice,
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: Text('🔥 આ ${_repeatedMistakes.length} પ્રશ્નોની ફરી પ્રેક્ટિસ કરો'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade700,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  if (_repeatedMistakes.isEmpty)
                    Card(
                      color: isDark ? const Color(0xFF0F172A) : Colors.green.shade50.withValues(alpha: 0.6),
                      child: const Padding(
                        padding: EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Icon(Icons.check_circle_outline, color: Colors.green, size: 28),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'ઉત્તમ! તમારી પાસે ૧ કરતાં વધુ વાર ખોટો પડેલ કોઈ પ્રશ્ન નથી.',
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ..._repeatedMistakes.map((m) => Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: Colors.red.shade300, width: 1.2),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${m.subject} • ${m.subTopic}',
                                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: Colors.red.shade100,
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: Colors.red.shade400),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(Icons.error_outline, size: 13, color: Colors.red),
                                            const SizedBox(width: 4),
                                            Flexible(
                                              child: Text(
                                                'આ પ્રશ્ન ${m.wrongCount} વાર ખોટો પડ્યો છે!',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.red.shade900,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                if (m.gujaratiQuestion.isNotEmpty) ...[
                                  Text(
                                    m.gujaratiQuestion,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5, color: Colors.blueAccent),
                                  ),
                                  const SizedBox(height: 4),
                                ],
                                Text(
                                  m.question,
                                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.green.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'સાચો જવાબ: ${String.fromCharCode(65 + m.correctAnswer)}. ${m.options[m.correctAnswer]}',
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.green.shade900),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )),
                ],
              ),
            ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
    );
  }
}
