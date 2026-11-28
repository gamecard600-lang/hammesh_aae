import 'package:flutter/material.dart';
import '../../models/exam_history.dart';
import '../../models/question.dart';
import '../../models/study_progress.dart';
import '../../services/ai_study_assistant_service.dart';
import '../../services/local_storage_service.dart';
import '../../services/question_service.dart';
import '../../services/revision_plan_service.dart';
import '../mock_test_setup_screen.dart';
import '../mistakes_screen.dart';
import '../question_practice_screen.dart';
import '../formula_handbook_screen.dart';

class AiStudyPlanScreen extends StatefulWidget {
  const AiStudyPlanScreen({super.key});

  @override
  State<AiStudyPlanScreen> createState() => _AiStudyPlanScreenState();
}

class _AiStudyPlanScreenState extends State<AiStudyPlanScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;
  Map<String, int> _topicMistakes = {};
  List<ExamHistory> _history = [];
  List<StudyProgress> _progress = [];

  String _weakAreasAnalysis = '';
  String _studyPlanText = '';
  bool _isGeneratingAnalysis = false;

  Map<int, bool> _dailyChecklist = {};
  Set<int> _completedDays = {};
  int _expandedDayIndex = 0;
  late String _todayDateKey;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _todayDateKey = RevisionPlanService.getTodayDateKey();
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final results = await Future.wait([
      LocalStorageService.loadTopicMistakes(),
      LocalStorageService.loadExamHistory(),
      LocalStorageService.loadCombinedStudyProgress(),
      RevisionPlanService.loadDailyChecklist(_todayDateKey),
      RevisionPlanService.loadCompletedDays(),
    ]);

    _topicMistakes = results[0] as Map<String, int>;
    _history = (results[1] as List<ExamHistory>).where((e) => !e.isPracticeRetry).toList();
    _progress = results[2] as List<StudyProgress>;
    _dailyChecklist = results[3] as Map<int, bool>;
    _completedDays = results[4] as Set<int>;

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }

    _generateAiInsights();
  }

  Future<void> _generateAiInsights() async {
    setState(() {
      _isGeneratingAnalysis = true;
    });

    final weakFuture = AiStudyAssistantService.analyzeWeakAreas(
      topicMistakes: _topicMistakes,
      history: _history,
    );

    final planFuture = AiStudyAssistantService.generateStudyPlan(
      topicMistakes: _topicMistakes,
      history: _history,
      progress: _progress,
    );

    final outcomes = await Future.wait([weakFuture, planFuture]);

    if (!mounted) return;
    setState(() {
      _weakAreasAnalysis = outcomes[0];
      _studyPlanText = outcomes[1];
      _isGeneratingAnalysis = false;
    });
  }

  void _toggleChecklistItem(int index) async {
    setState(() {
      _dailyChecklist[index] = !(_dailyChecklist[index] ?? false);
    });
    await RevisionPlanService.saveDailyChecklist(_todayDateKey, _dailyChecklist);
  }

  void _toggleDayCompletion(int dayNumber) async {
    await RevisionPlanService.toggleCompletedDay(dayNumber);
    final updated = await RevisionPlanService.loadCompletedDays();
    setState(() {
      _completedDays = updated;
    });
  }

  // --- LAUNCH TODAY'S PRACTICE BUTTON ROUTINES ---
  Future<void> _launchTodayTechnicalPractice(RevisionPlanDay day) async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('⚡ Loading 50 Technical MCQs for Day ${day.dayNumber}...')),
    );

    List<Question> selectedQuestions = [];
    for (final topicName in day.technicalTopics) {
      final topicQs = await QuestionService.loadQuestionsBySubTopic('All', topicName);
      selectedQuestions.addAll(topicQs);
      if (selectedQuestions.length >= 50) break;
    }

    if (selectedQuestions.isEmpty) {
      selectedQuestions = await QuestionService.loadQuestionsBySubject('Thermodynamics');
    }

    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuestionPracticeScreen(
          questions: selectedQuestions.take(50).toList(),
          subject: 'Technical Day ${day.dayNumber}',
          subTopic: day.technicalCoverage,
        ),
      ),
    );
  }

  Future<void> _launchTodayNonTechPractice(RevisionPlanDay day) async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('📘 Loading 30 Non-Technical MCQs (${day.nonTechnicalSubject})...')),
    );

    final nonTechQs = await QuestionService.loadQuestionsBySubject(day.nonTechnicalSubject);

    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuestionPracticeScreen(
          questions: nonTechQs.take(30).toList(),
          subject: day.nonTechnicalSubject,
          subTopic: day.nonTechnicalCoverage,
        ),
      ),
    );
  }

  void _launchMistakeReview() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MistakesScreen()),
    );
  }

  void _launchTodayMockTest() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MockTestSetupScreen()),
    );
  }

  void _launchFormulaSheet() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const FormulaHandbookScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GSSSB AAE Combined Revision Plan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _generateAiInsights,
            tooltip: 'રિફ્રેશ કરો',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.event_note), text: '15-Day Plan'),
            Tab(icon: Icon(Icons.check_circle_outline), text: 'Checklist'),
            Tab(icon: Icon(Icons.psychology), text: 'AI Insights'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _build15DayPlanTab(),
                _buildDailyChecklistTab(),
                _buildAiInsightsTab(),
              ],
            ),
    );
  }

  // --- TAB 1: 15-DAY COMBINED SCHEDULE & FIXED TIMETABLE ---
  Widget _build15DayPlanTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildPlanSummaryCard(),
        const SizedBox(height: 16),
        _buildFixedTimetableCard(),
        const SizedBox(height: 16),
        _build15DayInteractiveCards(),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildPlanSummaryCard() {
    final completedCount = _completedDays.length;
    final double pct = completedCount / 15.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.indigo.shade900, Colors.blue.shade800],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.stars, color: Colors.amber, size: 28),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  '🎯 GSSSB AAE Combined Revision Plan',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            '15 દિવસ (22 નવેમ્બર થી 6 ડિસેમ્બર) | દૈનિક 9 કલાક અભ્યાસ\n• Technical: 6 કલાક | Non-Technical: 3 કલાક\n• દૈનિક 50 Tech MCQs + 30 Non-Tech MCQs + 20 Mistake Review + 1 Mock Test',
            style: TextStyle(color: Colors.white70, fontSize: 12.5, height: 1.4),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Overall Days Completed: $completedCount / 15', style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 12)),
              Text('${(pct * 100).toInt()}% Done', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(value: pct, minHeight: 6, backgroundColor: Colors.white24, valueColor: const AlwaysStoppedAnimation(Colors.amber)),
          ),
        ],
      ),
    );
  }

  Widget _buildFixedTimetableCard() {
    final slots = [
      ('6:00 – 8:00', 'Technical Theory Revision', '2 કલાક', Colors.blue.shade50),
      ('8:00 – 8:30', 'બ્રેક', '30 મિનિટ', Colors.grey.shade100),
      ('8:30 – 10:00', 'Technical Numerical + 50 MCQs', '1.5 કલાક', Colors.blue.shade50),
      ('10:00 – 10:30', 'બ્રેક', '30 મિનિટ', Colors.grey.shade100),
      ('10:30 – 12:00', 'Non-Technical Revision', '1.5 કલાક', Colors.green.shade50),
      ('12:00 – 2:00', 'જમવાનું અને આરામ', '2 કલાક', Colors.grey.shade100),
      ('2:00 – 3:00', 'Non-Technical 30 MCQs + PYQ', '1 કલાક', Colors.green.shade50),
      ('3:00 – 4:00', 'Technical Weak Topics Revision', '1 કલાક', Colors.orange.shade50),
      ('4:00 – 5:00', 'Daily Mock Test', '1 કલાક', Colors.purple.shade50),
      ('5:00 – 6:00', 'Mock Analysis & Error Notebook', '1 કલાક', Colors.purple.shade50),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.schedule, color: Colors.blue),
                SizedBox(width: 8),
                Expanded(
                  child: Text('1. દરરોજનું Fixed Timetable (9 કલાક)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...slots.map((s) => Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: s.$4,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 85,
                        child: Text(s.$1, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5)),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(s.$2, style: const TextStyle(fontSize: 12), maxLines: 2, overflow: TextOverflow.ellipsis),
                      ),
                      const SizedBox(width: 6),
                      Text(s.$3, style: TextStyle(fontSize: 11, color: Colors.grey.shade700, fontWeight: FontWeight.bold)),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  // --- INTERACTIVE DAY CARDS WITH DIRECT PRACTICE LAUNCH BUTTONS ---
  Widget _build15DayInteractiveCards() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Icon(Icons.calendar_month, color: Colors.indigo),
              SizedBox(width: 8),
              Expanded(
                child: Text('2. Day-wise Interactive Practice Schedule', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        ...RevisionPlanService.schedule15Days.map((day) {
          final isExpanded = _expandedDayIndex == day.dayNumber;
          final isCompleted = _completedDays.contains(day.dayNumber);

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            elevation: isExpanded ? 3 : 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: isCompleted ? Colors.green.shade400 : (isExpanded ? Colors.blue.shade400 : Colors.grey.shade300),
                width: isCompleted || isExpanded ? 1.5 : 1,
              ),
            ),
            child: ExpansionTile(
              key: PageStorageKey('day_${day.dayNumber}'),
              initiallyExpanded: day.dayNumber == 1,
              onExpansionChanged: (expanded) {
                if (expanded) {
                  setState(() => _expandedDayIndex = day.dayNumber);
                }
              },
              leading: CircleAvatar(
                backgroundColor: isCompleted ? Colors.green : (isExpanded ? Colors.blue : Colors.indigo.shade100),
                foregroundColor: isCompleted || isExpanded ? Colors.white : Colors.indigo.shade900,
                child: Text('${day.dayNumber}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              ),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      day.displayDate,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13.5,
                        color: isCompleted ? Colors.green.shade800 : Colors.black87,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      isCompleted ? Icons.check_box : Icons.check_box_outline_blank,
                      color: isCompleted ? Colors.green : Colors.grey,
                    ),
                    onPressed: () => _toggleDayCompletion(day.dayNumber),
                    tooltip: 'Mark Day Completed',
                  ),
                ],
              ),
              subtitle: Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(4)),
                    child: Text('Tech: ${day.technicalCoverage.split("(").first}', style: TextStyle(fontSize: 10.5, color: Colors.blue.shade900, fontWeight: FontWeight.bold)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: Colors.purple.shade50, borderRadius: BorderRadius.circular(4)),
                    child: Text(day.mockTestType, style: TextStyle(fontSize: 10.5, color: Colors.purple.shade900, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('📘 આજે કવર થતા વિષયો અને ટોપિક્સ:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(height: 6),
                      Text('• Technical: ${day.technicalCoverage}', style: const TextStyle(fontSize: 12.5, height: 1.3)),
                      const SizedBox(height: 4),
                      Text('• Non-Tech: ${day.nonTechnicalCoverage}', style: TextStyle(fontSize: 12.5, color: Colors.green.shade800, fontWeight: FontWeight.w500, height: 1.3)),
                      const SizedBox(height: 14),
                      const Text('⚡ Direct Day-wise Practice Actions:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.indigo)),
                      const SizedBox(height: 10),

                      // 1. Solve 50 Technical MCQs
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _launchTodayTechnicalPractice(day),
                          icon: const Icon(Icons.play_arrow, size: 18),
                          label: const Text('🚀 Solve Today\'s Technical MCQs (50 Qs)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade700,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // 2. Solve 30 Non-Tech MCQs
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _launchTodayNonTechPractice(day),
                          icon: const Icon(Icons.assignment, size: 18),
                          label: Text('📘 Solve Non-Tech MCQs: ${day.nonTechnicalSubject} (30 Qs)', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal.shade700,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      Row(
                        children: [
                          // 3. Mistakes
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _launchMistakeReview,
                              icon: const Icon(Icons.history, size: 16),
                              label: const Text('20 Mistakes', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                              style: OutlinedButton.styleFrom(foregroundColor: Colors.red.shade800),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // 4. Mock Test
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _launchTodayMockTest,
                              icon: const Icon(Icons.timer, size: 16),
                              label: const Text('Mock Test', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                              style: OutlinedButton.styleFrom(foregroundColor: Colors.purple.shade800),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // 5. Formulas
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _launchFormulaSheet,
                              icon: const Icon(Icons.menu_book, size: 16),
                              label: const Text('Formulas', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                              style: OutlinedButton.styleFrom(foregroundColor: Colors.indigo.shade800),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  // --- TAB 2: DAILY COMPLETION CHECKLIST ---
  Widget _buildDailyChecklistTab() {
    int completedCount = 0;
    for (int i = 0; i < RevisionPlanService.dailyChecklistItems.length; i++) {
      if (_dailyChecklist[i] == true) completedCount++;
    }
    double progressPct = completedCount / RevisionPlanService.dailyChecklistItems.length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: Colors.blue.shade50,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text('Daily Completion Tracker', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    ),
                    Text('$completedCount / ${RevisionPlanService.dailyChecklistItems.length} Complete', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue, fontSize: 13)),
                  ],
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(value: progressPct, minHeight: 8, borderRadius: BorderRadius.circular(4)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('દરરોજની Completion Checklist', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 8),
                ...List.generate(RevisionPlanService.dailyChecklistItems.length, (idx) {
                  final isChecked = _dailyChecklist[idx] ?? false;
                  return CheckboxListTile(
                    value: isChecked,
                    onChanged: (_) => _toggleChecklistItem(idx),
                    title: Text(
                      RevisionPlanService.dailyChecklistItems[idx],
                      style: TextStyle(
                        fontSize: 12.5,
                        decoration: isChecked ? TextDecoration.lineThrough : null,
                        color: isChecked ? Colors.grey : Colors.black87,
                      ),
                    ),
                    dense: true,
                    activeColor: Colors.green,
                  );
                }),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // --- TAB 3: AI INSIGHTS ---
  Widget _buildAiInsightsTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildMotivationalHeader(),
        const SizedBox(height: 16),
        _buildWeakTopicsSummaryCard(),
        const SizedBox(height: 20),
        _buildAiSectionCard(
          title: '🎯 AI Weakness Coach (નબળા ટોપિક્સ)',
          icon: Icons.psychology,
          iconColor: Colors.orange,
          content: _weakAreasAnalysis,
          isLoading: _isGeneratingAnalysis,
        ),
        const SizedBox(height: 20),
        _buildAiSectionCard(
          title: '📅 Personalized Daily Study Plan',
          icon: Icons.event_note,
          iconColor: Colors.blue,
          content: _studyPlanText,
          isLoading: _isGeneratingAnalysis,
        ),
        const SizedBox(height: 30),
      ],
    );
  }

  Widget _buildMotivationalHeader() {
    double avgAccuracy = 0;
    if (_history.isNotEmpty) {
      avgAccuracy = _history.fold<double>(0, (p, e) => p + e.accuracy) / _history.length;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade900, Colors.indigo.shade700],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.stars, color: Colors.amber, size: 28),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  '🎯 AI Achievement Insights',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            avgAccuracy > 0
                ? 'તમારી સરેરાશ ટેસ્ટ Accuracy ${avgAccuracy.toStringAsFixed(1)}% છે! નબળા ટોપિક્સ પર ધ્યાન આપીને તેને 85%+ સુધી લઈ જાઓ.'
                : 'નિયમિત ટોપિક વાઈઝ ટેસ્ટ આપીને તમારો પર્સનલાઈઝડ AI સ્ટડી પ્લાન મેળવો.',
            style: const TextStyle(color: Colors.white70, fontSize: 12.5, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildWeakTopicsSummaryCard() {
    final sortedMistakes = _topicMistakes.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '🤖 My Weak Areas Breakdown',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 12),
            if (sortedMistakes.isEmpty)
              const Text('હજુ કોઈ નબળા ટોપિક નોંધાયા નથી. ખુબ સરસ!', style: TextStyle(color: Colors.grey))
            else
              ...sortedMistakes.take(5).map((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '• ${e.key}',
                            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12.5),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.red.shade200),
                          ),
                          child: Text(
                            '${e.value} મિસ્ટેક્સ',
                            style: TextStyle(fontSize: 11, color: Colors.red.shade700, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  )),
          ],
        ),
      ),
    );
  }

  Widget _buildAiSectionCard({
    required String title,
    required IconData icon,
    required Color iconColor,
    required String content,
    required bool isLoading,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: iconColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                      SizedBox(width: 12),
                      Text('AI એનાલિસિસ કરી રહ્યું છે...', style: TextStyle(fontSize: 13, color: Colors.grey)),
                    ],
                  ),
                ),
              )
            else
              SelectableText(
                content.isNotEmpty ? content : 'એનાલિસિસ ડેટા ઉપલબ્ધ નથી.',
                style: const TextStyle(fontSize: 13, height: 1.5),
              ),
          ],
        ),
      ),
    );
  }
}
