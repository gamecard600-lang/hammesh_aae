import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/exam_history.dart';
import '../models/exam_result.dart';
import '../data/subjects.dart';
import '../data/nontechnical_subjects.dart';
import '../data/subject_json_map.dart';
import '../services/local_storage_service.dart';
import '../services/question_service.dart';
import '../services/analytics_service.dart';
import '../services/answer_checker.dart';
import 'result_screen.dart';
import 'package:fl_chart/fl_chart.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  List<ExamHistory> _history = [];
  bool _isLoading = true;
  String _selectedSubjectFilter = 'All Subjects';
  String _selectedSortBy = 'Lowest Net %';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final history = await LocalStorageService.loadExamHistory();

    if (mounted) {
      setState(() {
        _history = history;
        _isLoading = false;
      });
    }
  }

  List<ExamHistory> get _validHistory =>
      _history.where((e) => !e.isPracticeRetry).toList();

  double get _avgNetPercentage {
    final valid = _validHistory;
    if (valid.isEmpty) return 0.0;
    final totalPct = valid.map((e) => e.percentage).reduce((a, b) => a + b);
    return totalPct / valid.length;
  }

  double get _bestNetPercentage {
    final valid = _validHistory;
    if (valid.isEmpty) return 0.0;
    return valid.map((e) => e.percentage).reduce((a, b) => a > b ? a : b);
  }

  double get _overallAccuracy {
    int totalCorrect = 0;
    int totalAttempted = 0;
    for (var h in _history) {
      if (h.isPracticeRetry) continue;
      totalCorrect += h.correct;
      totalAttempted += (h.correct + h.wrong);
    }
    return totalAttempted > 0 ? (totalCorrect / totalAttempted) * 100.0 : 0.0;
  }

  int get _totalQuestionsSolved {
    final Set<String> processedIds = {};
    int total = 0;
    for (var h in _history) {
      if (h.isPracticeRetry) continue;
      final key = h.id.isNotEmpty ? h.id : '${h.subject}_${h.date}_${h.score}_${h.totalQuestions}';
      if (processedIds.contains(key)) continue;
      processedIds.add(key);
      total += (h.correct + h.wrong);
    }
    return total;
  }

  Future<void> _clearAllProgress() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Progress?'),
        content: const Text('આનાથી તમારી બધી જ ટેસ્ટ હિસ્ટ્રી અને મિસ્ટેક્સ ડિલીટ થઈ જશે.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('Clear Everything'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await LocalStorageService.clearAll();
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Performance Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _clearAllProgress,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildOverallStats(),
                  const SizedBox(height: 24),
                  _buildPerformanceChart(),
                  const SizedBox(height: 24),
                  _buildWeakTopicsSection(),
                  const SizedBox(height: 24),
                  _buildSubjectPerformanceSection(),
                  const SizedBox(height: 24),
                  _buildRecentHistory(),
                  const SizedBox(height: 32),
                  _buildDataManagement(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  Widget _buildOverallStats() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text('Overall Performance', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(child: _buildStatItem('${_validHistory.length}', 'Total Tests')),
                Expanded(child: _buildStatItem('${_bestNetPercentage.toStringAsFixed(2)}%', 'Best Net %')),
                Expanded(child: _buildStatItem('${_avgNetPercentage.toStringAsFixed(2)}%', 'Avg Net %')),
                Expanded(child: _buildStatItem('${_overallAccuracy.toStringAsFixed(2)}%', 'Accuracy')),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Total Questions Solved: $_totalQuestionsSolved (Attempted)',
              style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.w500, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceChart() {
    final validHistory = _validHistory;
    if (validHistory.isEmpty) return const SizedBox.shrink();

    // Take last 10 tests and reverse to display in chronological order
    final recentHistory = validHistory.take(10).toList().reversed.toList();

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '📈 Score Trend (Last 10 Tests)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              'માર્ક્સ નેગેટિવ ડિડક્શન પછીની નેટ ટકાવારી (Net %)',
              style: TextStyle(fontSize: 11.5, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: true, drawVerticalLine: false),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 32,
                        getTitlesWidget: (val, meta) => Text(
                          '${val.toInt()}%',
                          style: const TextStyle(fontSize: 9, color: Colors.grey),
                        ),
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  minX: 0,
                  maxX: (recentHistory.length - 1).toDouble().clamp(0, 9),
                  minY: 0,
                  maxY: 100,
                  lineBarsData: [
                    LineChartBarData(
                      spots: recentHistory.asMap().entries.map((e) {
                        return FlSpot(e.key.toDouble(), e.value.percentage.clamp(0.0, 100.0));
                      }).toList(),
                      isCurved: true,
                      color: Colors.blue.shade700,
                      barWidth: 3.5,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        color: Colors.blue.withValues(alpha: 0.15),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue)),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(label, style: const TextStyle(fontSize: 11.5, color: Colors.grey)),
        ),
      ],
    );
  }

  Widget _buildWeakTopicsSection() {
    final allTopicAccuracies = AnalyticsService.calculateTopicAccuracies(_history);

    // Filter by subject if selected
    List<TopicAccuracy> filtered = allTopicAccuracies;
    if (_selectedSubjectFilter != 'All Subjects') {
      final selectedNorm = SubjectJsonMap.normalizeSubjectName(_selectedSubjectFilter);
      filtered = filtered.where((t) => SubjectJsonMap.normalizeSubjectName(t.subject) == selectedNorm).toList();
    }

    // Filter genuine weak topics with sufficient data (>= 5 attempts and Net % < 60%)
    List<TopicAccuracy> weakTopics = filtered.where((t) => !t.insufficientData && t.isWeak).toList();

    // Sort according to selection
    if (_selectedSortBy == 'Lowest Net %') {
      weakTopics.sort((a, b) => a.netPercentage.compareTo(b.netPercentage));
    } else if (_selectedSortBy == 'Lowest Accuracy') {
      weakTopics.sort((a, b) => a.accuracyPercentage.compareTo(b.accuracyPercentage));
    } else if (_selectedSortBy == 'Most Attempts') {
      weakTopics.sort((a, b) => b.totalAttempts.compareTo(a.totalAttempts));
    }

    final allSubjectsList = [...technicalSubjects, ...nonTechnicalSubjects];
    final subjectOptions = ['All Subjects', ...allSubjectsList.map((s) => s.name)];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Text(
                '⚠️ Weak Topic Analytics',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.redAccent),
              ),
            ),
            PopupMenuButton<String>(
              initialValue: _selectedSortBy,
              onSelected: (val) => setState(() => _selectedSortBy = val),
              icon: const Icon(Icons.sort_rounded, size: 20),
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'Lowest Net %', child: Text('Sort: Lowest Net %')),
                PopupMenuItem(value: 'Lowest Accuracy', child: Text('Sort: Lowest Accuracy')),
                PopupMenuItem(value: 'Most Attempts', child: Text('Sort: Most Attempts')),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Subject Filter Bar
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: subjectOptions.map((subj) {
              final isSelected = _selectedSubjectFilter == subj;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: FilterChip(
                  selected: isSelected,
                  label: Text(subj, style: TextStyle(fontSize: 11.5, color: isSelected ? Colors.white : Colors.black87)),
                  selectedColor: Colors.red.shade600,
                  onSelected: (val) {
                    setState(() {
                      _selectedSubjectFilter = subj;
                    });
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),

        if (weakTopics.isEmpty)
          Card(
            color: Colors.amber.shade50.withValues(alpha: 0.6),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.orange, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _history.isEmpty
                          ? 'હજી સુધી કોઈ ટેસ્ટ આપેલ નથી. Weak Topics વિશ્લેષણ માટે ટેસ્ટ સોલ્વ કરો.'
                          : 'Not enough attempt data for this filter. પૂરતો ડેટા નથી — ચોક્કસ Weak Topics વિશ્લેષણ જોવા માટે ઓછામાં ઓછા 5 પ્રશ્નો ઉકેલો.',
                      style: const TextStyle(fontSize: 13, height: 1.4, color: Colors.black87),
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          ...weakTopics.take(6).map((t) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${t.subject} - ${t.subTopic}',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.red.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Net: ${t.netPercentage.toStringAsFixed(2)}%',
                              style: TextStyle(color: Colors.red.shade900, fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('પ્રયાસ: ${t.totalAttempts}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                          Text('✅ સાચા: ${t.correctCount}', style: const TextStyle(fontSize: 12, color: Colors.green)),
                          Text('❌ ખોટા: ${t.wrongCount}', style: const TextStyle(fontSize: 12, color: Colors.red)),
                          Text('Acc: ${t.accuracyPercentage.toStringAsFixed(1)}%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.indigo)),
                        ],
                      ),
                    ],
                  ),
                ),
              )),
      ],
    );
  }

  Widget _buildSubjectPerformanceSection() {
    // Subject net performance calculation across completed tests
    final Map<String, _SubjectCounter> subjectCounters = {};

    for (final h in _history) {
      if (h.isPracticeRetry) continue;
      if (h.questions.isNotEmpty) {
        for (int i = 0; i < h.questions.length; i++) {
          final q = h.questions[i];
          final sel = i < h.selectedAnswers.length ? h.selectedAnswers[i] : null;
          final msqSel = i < h.selectedMSQAnswers.length ? h.selectedMSQAnswers[i] : <int>[];

          final isNotAnswered = q.isMSQ ? msqSel.isEmpty : sel == null;
          if (isNotAnswered) continue;

          String rawSubj = q.subject.trim();
          if (rawSubj.isEmpty || rawSubj == 'Mock Test' || rawSubj == 'Full Mock Test' || rawSubj.startsWith('Part-B')) {
            rawSubj = h.subject.trim();
          }

          final normSubj = SubjectJsonMap.normalizeSubjectName(rawSubj);
          if (normSubj.isEmpty || normSubj == 'Mock Test' || normSubj == 'Full Mock Test' || normSubj.startsWith('Part-B')) {
            continue;
          }

          subjectCounters.putIfAbsent(normSubj, () => _SubjectCounter(subject: normSubj));

          final isCorrect = AnswerChecker.isCorrect(
            isMSQ: q.isMSQ,
            selectedAnswer: sel,
            selectedAnswers: msqSel,
            correctAnswer: q.correctAnswer,
            correctAnswers: q.correctAnswers,
          );

          subjectCounters[normSubj]!.attempted++;
          if (isCorrect) {
            subjectCounters[normSubj]!.correct++;
          } else {
            subjectCounters[normSubj]!.wrong++;
          }
        }
      } else {
        String rawSubj = h.subject.trim();
        final normSubj = SubjectJsonMap.normalizeSubjectName(rawSubj);
        if (normSubj.isEmpty || normSubj == 'Mock Test' || normSubj == 'Full Mock Test' || normSubj.startsWith('Part-B')) {
          continue;
        }

        subjectCounters.putIfAbsent(normSubj, () => _SubjectCounter(subject: normSubj));
        subjectCounters[normSubj]!.attempted += (h.correct + h.wrong);
        subjectCounters[normSubj]!.correct += h.correct;
        subjectCounters[normSubj]!.wrong += h.wrong;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('વિષય મુજબ પરફોર્મન્સ (Subject Net Performance)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        ...[...technicalSubjects, ...nonTechnicalSubjects].map((s) {
          final counter = subjectCounters[s.name];
          final int attempted = counter?.attempted ?? 0;
          final int correct = counter?.correct ?? 0;
          final int wrong = counter?.wrong ?? 0;

          final double posMarks = correct * 1.0;
          final double negMarks = wrong * 0.25;
          final double netMarks = posMarks - negMarks;
          final double maxAttemptedMarks = attempted * 1.0;

          final bool hasData = attempted > 0;
          final double netPct = maxAttemptedMarks > 0 ? (netMarks / maxAttemptedMarks) * 100.0 : 0.0;

          Color barColor = Colors.grey;
          if (hasData) {
            if (netPct >= 75) {
              barColor = Colors.teal;
            } else if (netPct >= 60) {
              barColor = Colors.blue;
            } else {
              barColor = Colors.red;
            }
          }

          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          s.name,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        hasData ? 'Net: ${netPct.toStringAsFixed(2)}%' : 'Insufficient Data',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: hasData ? barColor : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (hasData) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('પ્રયાસ: $attempted', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                        Text('✅ સાચા: $correct', style: const TextStyle(fontSize: 11, color: Colors.green)),
                        Text('❌ ખોટા: $wrong', style: const TextStyle(fontSize: 11, color: Colors.red)),
                        Text('Net Marks: ${netMarks.toStringAsFixed(2)}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.indigo)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: (netPct / 100.0).clamp(0.0, 1.0),
                        minHeight: 8,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation<Color>(barColor),
                      ),
                    ),
                  ] else ...[
                    const Text('આ વિષય માટે પૂરતો ટેસ્ટ અટેમ્પ્ટ ડેટા મળ્યો નથી.', style: TextStyle(fontSize: 11, color: Colors.grey)),
                  ],
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildRecentHistory() {
    if (_history.isEmpty) return const SizedBox.shrink();
    final recent = _history.take(10).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Recent Test History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        ...recent.map((h) => Card(
          margin: const EdgeInsets.only(bottom: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            dense: true,
            onTap: () async {
              final result = h.toExamResult();
              if (result.questions.isNotEmpty) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ResultScreen(result: result),
                  ),
                );
              } else {
                final questions = await QuestionService.loadQuestionsBySubject(h.subject);
                final fallbackResult = ExamResult(
                  subject: h.subject,
                  subTopic: h.subTopic,
                  totalQuestions: h.totalQuestions,
                  correct: h.correct,
                  wrong: h.wrong,
                  skipped: h.skipped,
                  score: h.score,
                  percentage: h.percentage,
                  accuracy: h.accuracy,
                  questions: questions.take(h.totalQuestions).toList(),
                  selectedAnswers: List.filled(h.totalQuestions, null),
                  selectedMSQAnswers: List.generate(h.totalQuestions, (_) => []),
                  date: h.date,
                );
                if (mounted) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ResultScreen(result: fallbackResult),
                    ),
                  );
                }
              }
            },
            title: Text(h.subject, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${h.subTopic} • ${h.date.contains('T') ? h.date.split('T')[0] : h.date}'),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'Net: ${h.percentage.toStringAsFixed(2)}%',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
                ),
                Text(
                  '${h.score.toStringAsFixed(2)} / ${h.totalQuestions}',
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                ),
              ],
            ),
          ),
        )),
      ],
    );
  }

  Widget _buildDataManagement() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Data Management', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _showBackupDialog,
                icon: const Icon(Icons.backup),
                label: const Text('Backup'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade50, foregroundColor: Colors.blue),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _showRestoreDialog,
                icon: const Icon(Icons.restore),
                label: const Text('Restore'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade50, foregroundColor: Colors.green),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showBackupDialog() async {
    final json = await LocalStorageService.generateBackupJson();
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Backup Data'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('તમારો બેકઅપ કોડ કોપી કરો:'),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(4)),
              child: Text(json, maxLines: 5, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, fontFamily: 'monospace')),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          ElevatedButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: json));
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Backup copied to clipboard!')));
              Navigator.pop(context);
            },
            child: const Text('Copy All'),
          ),
        ],
      ),
    );
  }

  void _showRestoreDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restore Data'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('બેકઅપ કોડ અહીં પેસ્ટ કરો:'),
            const SizedBox(height: 10),
            TextField(controller: controller, maxLines: 5, decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'Paste JSON here...'), style: const TextStyle(fontSize: 12)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final navigator = Navigator.of(context);
              try {
                if (controller.text.isEmpty) return;
                await LocalStorageService.restoreFromBackupJson(controller.text);
                if (!mounted) return;
                navigator.pop();
                _loadData();
                messenger.showSnackBar(const SnackBar(content: Text('Data restored successfully!')));
              } catch (e) {
                if (!mounted) return;
                messenger.showSnackBar(const SnackBar(content: Text('Invalid backup data!')));
              }
            },
            child: const Text('Restore'),
          ),
        ],
      ),
    );
  }
}

class _SubjectCounter {
  final String subject;
  int attempted = 0;
  int correct = 0;
  int wrong = 0;

  _SubjectCounter({required this.subject});
}
