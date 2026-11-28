import 'package:flutter/material.dart';
import 'screens/subjects_screen.dart';
import 'screens/bookmarks_screen.dart';
import 'screens/mistakes_screen.dart';
import 'screens/mock_test_setup_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/progress_screen.dart';

import 'screens/question_practice_screen.dart';
import 'screens/result_screen.dart';
import 'screens/study_material/study_material_subjects_screen.dart';
import 'models/exam_history.dart';
import 'models/exam_result.dart';
import 'models/study_progress.dart';
import 'services/local_storage_service.dart';
import 'services/competition_service.dart';
import 'services/apk_share_service.dart';
import 'services/auto_update_service.dart';
import 'services/data_migration_service.dart';
import 'screens/pyq_list_screen.dart';
import 'screens/ai_assistant/ai_study_plan_screen.dart';
import 'services/test_series_service.dart';
import 'models/practice_mode.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GsssbAaeApp());
}

class GsssbAaeApp extends StatefulWidget {
  const GsssbAaeApp({super.key});

  @override
  State<GsssbAaeApp> createState() => _GsssbAaeAppState();
}

class _GsssbAaeAppState extends State<GsssbAaeApp> {
  ThemeMode _themeMode = ThemeMode.light;

  @override
  void initState() {
    super.initState();
    _loadThemeMode();
  }

  Future<void> _loadThemeMode() async {
    await DataMigrationService.ensureDataPreservedAndMigrated();
    final mode = await LocalStorageService.loadThemeMode();
    if (mounted) {
      setState(() {
        _themeMode = mode == 'dark' ? ThemeMode.dark : ThemeMode.light;
      });
    }
  }

  void _updateThemeMode(String mode) {
    setState(() {
      _themeMode = mode == 'dark' ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GSSSB AAE Mechanical',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F172A),
          primary: const Color(0xFF0F172A),
          secondary: const Color(0xFF4F46E5),
          tertiary: const Color(0xFF0EA5E9),
          surfaceContainerHighest: const Color(0xFFF1F5F9),
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        cardTheme: CardThemeData(
          elevation: 2,
          shadowColor: Colors.black.withValues(alpha: 0.06),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: Colors.grey.shade200),
          ),
          color: Colors.white,
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF38BDF8),
          brightness: Brightness.dark,
          primary: const Color(0xFF38BDF8),
          secondary: const Color(0xFF818CF8),
          surface: const Color(0xFF0F172A),
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF0B0F19),
        cardTheme: CardThemeData(
          elevation: 2,
          shadowColor: Colors.black.withValues(alpha: 0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
          ),
          color: const Color(0xFF1E293B),
        ),
      ),
      themeMode: _themeMode,
      home: MainNavigationScreen(onThemeChanged: _updateThemeMode),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  final Function(String mode)? onThemeChanged;

  const MainNavigationScreen({super.key, this.onThemeChanged});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        AutoUpdateService.checkForUpdates();
      }
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      HomePage(onNavigateTab: (index) {
        setState(() => _currentIndex = index);
      }),
      const StudyMaterialSubjectsScreen(category: 'Technical'),
      const StudyMaterialSubjectsScreen(category: 'Non-Technical'),
      SettingsScreen(
        onDataChanged: () => setState(() {}),
        onThemeChanged: widget.onThemeChanged,
      ),
    ];

    return PopScope(
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_currentIndex != 0) {
          setState(() {
            _currentIndex = 0;
          });
        }
      },
      child: Scaffold(
        body: pages[_currentIndex],
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          indicatorColor: const Color(0xFFDCEBFF),
          onDestinationSelected: (int index) {
            setState(() => _currentIndex = index);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_outlined),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_rounded),
              selectedIcon: Icon(Icons.menu_book_rounded),
              label: 'Study',
            ),
            NavigationDestination(
              icon: Icon(Icons.library_books_outlined),
              selectedIcon: Icon(Icons.library_books),
              label: 'Non-Technical',
            ),
            NavigationDestination(
              icon: Icon(Icons.more_horiz_rounded),
              selectedIcon: Icon(Icons.more_horiz_rounded),
              label: 'More',
            ),
          ],
        ),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  final Function(int)? onNavigateTab;

  const HomePage({super.key, this.onNavigateTab});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _bookmarkCount = 0;
  int _mistakeCount = 0;
  int _completedTopics = 0;
  final int _totalTopics = 165;
  List<ExamHistory> _recentTests = [];
  double _avgScore = 0;
  int _totalSolved = 0;
  int _totalCorrect = 0;
  double _accuracy = 0;
  // ignore: unused_field
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final results = await Future.wait([
        LocalStorageService.loadBookmarks(),
        LocalStorageService.loadMistakes(),
        LocalStorageService.loadTopicMistakes(),
        LocalStorageService.loadExamHistory(),
        LocalStorageService.loadCombinedStudyProgress(),
      ]);

      final bookmarks = results[0] as Set<int>;
      final mistakes = results[1] as Set<int>;
      final history = results[3] as List<ExamHistory>;
      final progress = results[4] as List<StudyProgress>;

      double totalScore = 0;
      int solved = 0;
      int correct = 0;
      int validExamCount = 0;

      if (history.isNotEmpty) {
        for (final h in history) {
          if (h.isPracticeRetry) continue;
          totalScore += h.percentage;
          solved += (h.correct + h.wrong);
          correct += h.correct;
          validExamCount++;
        }
      }

      // Async background sync for competition results
      CompetitionService.syncPendingResults();

      if (!mounted) return;

      setState(() {
        _bookmarkCount = bookmarks.length;
        _mistakeCount = mistakes.length;
        _completedTopics = progress.where((p) => p.completed).length;
        _recentTests = history.where((e) => !e.isPracticeRetry).take(3).toList();
        _avgScore = validExamCount == 0 ? 0 : totalScore / validExamCount;
        _totalSolved = solved;
        _totalCorrect = correct;
        _accuracy = solved > 0 ? (correct / solved) * 100 : 0;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading home data: $e');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final double overallProgress = _totalTopics > 0 ? _completedTopics / _totalTopics : 0;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.amber, width: 2),
              ),
              child: const CircleAvatar(
                radius: 18,
                backgroundColor: Color(0xFF0F172A),
                child: Icon(Icons.person, color: Colors.white, size: 20),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 6,
                    children: [
                      const Text('Hello, AAE Aspirant!', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.teal.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.teal.shade300),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.wifi_off, size: 10, color: Colors.teal.shade800),
                            const SizedBox(width: 3),
                            Text('Offline Ready', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.teal.shade800)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Text('Prepare smartly today...', style: TextStyle(fontSize: 11, color: Colors.grey)),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: 'Share App',
            onPressed: () {
              ApkShareService.shareInstalledApk();
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildExamCountdownBanner(),
            const SizedBox(height: 16),
            _build15DayRevisionPlanBannerCard(),
            const SizedBox(height: 16),
            _buildProgressCard(overallProgress),
            const SizedBox(height: 20),
            _buildQuickAccessSection(),
            const SizedBox(height: 20),
            _buildTestSeriesBannerCard(),
            const SizedBox(height: 20),
            _buildTechnicalCard(),
            const SizedBox(height: 16),
            _buildNonTechnicalCard(),
            if (_recentTests.isNotEmpty) ...[
              const SizedBox(height: 20),
              _buildRecentActivity(),
            ],
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildExamCountdownBanner() {
    final examDate = DateTime(2026, 12, 7);
    final now = DateTime.now();
    final daysRemaining = examDate.difference(now).inDays;

    if (daysRemaining <= 0) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.amber.shade900, Colors.orange.shade800],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: Colors.white24,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.timer_outlined, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '🎯 GSSSB AAE EXAM TARGET 2026',
                  style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                ),
                const SizedBox(height: 2),
                Text(
                  '$daysRemaining Days Left! (07.12.2026)',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Official',
              style: TextStyle(color: Colors.orange.shade900, fontSize: 10.5, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _build15DayRevisionPlanBannerCard() {
    return Card(
      elevation: 4,
      shadowColor: Colors.indigo.withValues(alpha: 0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AiStudyPlanScreen()),
          ).then((_) => _loadData());
        },
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              colors: [Color(0xFF0F172A), Color(0xFF1E1B4B), Color(0xFF312E81)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.amber.withValues(alpha: 0.4), width: 1.5),
                ),
                child: const Icon(Icons.calendar_month_rounded, color: Colors.amberAccent, size: 28),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('📅 GSSSB AAE 15-Day Combined Plan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                    SizedBox(height: 4),
                    Text('દૈનિક 9 કલાક અભ્યાસ | Technical (6h) + Non-Tech (3h) | 165 Topics', style: TextStyle(color: Colors.white70, fontSize: 11.5, height: 1.3)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Colors.white12,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }



  Widget _buildProgressCard(double overallProgress) {
    final percentageInt = (overallProgress * 100).toInt();

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ProgressScreen()),
          ).then((_) => _loadData());
        },
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 58,
                    height: 58,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 58,
                          height: 58,
                          child: CircularProgressIndicator(
                            value: overallProgress,
                            strokeWidth: 6,
                            backgroundColor: Colors.indigo.shade50,
                            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF4F46E5)),
                          ),
                        ),
                        Text(
                          '$percentageInt%',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF4F46E5)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Syllabus Completion', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.indigo.shade50,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text('Dashboard ›', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.indigo.shade800)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text('$_completedTopics of $_totalTopics Subtopics Completed', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Divider(height: 1, color: Colors.grey.shade200),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatPill('Solved', '$_totalSolved', Icons.check_circle_outline, Colors.blue),
                  _buildStatPill('Correct', '$_totalCorrect', Icons.thumb_up_alt_outlined, Colors.green),
                  _buildStatPill('Accuracy', '${_accuracy.toStringAsFixed(0)}%', Icons.insights_rounded, Colors.purple),
                  _buildStatPill('Avg Score', '${_avgScore.toStringAsFixed(0)}%', Icons.stars_rounded, Colors.amber.shade900),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatPill(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: color)),
          ],
        ),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 10.5, color: Colors.grey, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildQuickAccessSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Access',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              SizedBox(
                width: 72,
                child: _buildQuickIconItem('Mock Test', Icons.timer_outlined, Colors.orange, () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const MockTestSetupScreen())).then((_) => _loadData());
                }),
              ),
              const SizedBox(width: 6),
              SizedBox(
                width: 72,
                child: _buildQuickIconItem('PYQ Papers', Icons.history_edu, Colors.indigo, () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const PyqListScreen())).then((_) => _loadData());
                }),
              ),
              const SizedBox(width: 6),
              SizedBox(
                width: 72,
                child: _buildQuickIconItem('Bookmarks', Icons.star_outlined, Colors.amber.shade800, () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const BookmarksScreen())).then((_) => _loadData());
                }, badge: _bookmarkCount > 0 ? '$_bookmarkCount' : null),
              ),
              const SizedBox(width: 6),
              SizedBox(
                width: 72,
                child: _buildQuickIconItem('Mistakes', Icons.error_outline, Colors.red, () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const MistakesScreen())).then((_) => _loadData());
                }, badge: _mistakeCount > 0 ? '$_mistakeCount' : null),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuickIconItem(String label, IconData icon, Color color, VoidCallback onTap, {String? badge}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                if (badge != null)
                  Positioned(
                    top: -4,
                    right: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                      decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                      constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                      child: Text(
                        badge,
                        style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTestSeriesBannerCard() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.indigo.shade200),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [Colors.indigo.shade900, Colors.blue.shade900],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                Icon(Icons.assignment_turned_in, color: Colors.amberAccent, size: 24),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '🎯 GSSSB AAE Test Series 2026',
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'સત્તાવાર 419/2026-27 વેટજ મુજબ 60 માર્ક્સનું Part-B Mock અને Old PYQ Papers આપો.',
              style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.3),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (_) => const Center(child: CircularProgressIndicator()),
                      );
                      final mockQuestions = await TestSeriesService.generate60MarkPartBMockTest();
                      if (!mounted) return;
                      Navigator.pop(context);

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => QuestionPracticeScreen(
                            questions: mockQuestions,
                            subject: 'Part-B 60-Mark Full Mock Test',
                            subTopic: 'GSSSB Advt 419/2026-27 Official Blueprint',
                            config: const PracticeConfig(
                              mode: PracticeMode.mockTest,
                              timerEnabled: true,
                              negativeMarking: true,
                              instantResult: false,
                              durationMinutes: 60,
                            ),
                          ),
                        ),
                      ).then((_) => _loadData());
                    },
                    icon: const Icon(Icons.play_arrow_rounded, size: 18),
                    label: const Text('60-Mark Full Mock', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber.shade700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const PyqListScreen())).then((_) => _loadData());
                    },
                    icon: const Icon(Icons.history_edu, size: 18, color: Colors.white),
                    label: const Text('PYQ Papers', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.white),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTechnicalCard() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.blue.shade100),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [Colors.blue.shade50, Colors.indigo.shade50],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(Icons.engineering_outlined, color: Colors.blue.shade800),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Technical Subject Modules',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const SubjectsScreen(category: 'Technical'))).then((_) => _loadData());
                  },
                  child: const Text('View All ›', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Thermodynamics, Fluid Mechanics, SOM, TOM, Manufacturing & Automobile Engineering.',
              style: TextStyle(fontSize: 12, color: Colors.black87, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNonTechnicalCard() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.teal.shade100),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [Colors.teal.shade50, Colors.green.shade50],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(Icons.account_balance_outlined, color: Colors.teal.shade800),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Non-Technical Subject Modules',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const StudyMaterialSubjectsScreen(category: 'Non-Technical'))).then((_) => _loadData());
                  },
                  child: const Text('View All ›', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'ભારતીય બંધારણ (Constitution of India) - GSSSB Part-A Non-Tech Preparation.',
              style: TextStyle(fontSize: 12, color: Colors.black87, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivity() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Text(
                'Recent Test Performance',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ProgressScreen())).then((_) => _loadData());
              },
              child: const Text('All Tests ›', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ..._recentTests.map((test) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                dense: true,
                title: Text(test.subject, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                subtitle: Text('${test.totalQuestions} Questions • ${test.date.toString().split(' ')[0]}', style: const TextStyle(fontSize: 11)),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${test.percentage.toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: test.percentage >= 60 ? Colors.green.shade700 : Colors.orange.shade800,
                      ),
                    ),
                    Text('${test.score.toStringAsFixed(1)} / ${test.totalQuestions}', style: const TextStyle(fontSize: 10, color: Colors.grey)),
                  ],
                ),
                onTap: () {
                  final mockResult = ExamResult(
                    subject: test.subject,
                    subTopic: 'Exam Review',
                    totalQuestions: test.totalQuestions,
                    correct: test.correct,
                    wrong: test.wrong,
                    skipped: test.totalQuestions - test.correct - test.wrong,
                    score: test.score,
                    percentage: test.percentage,
                    accuracy: test.percentage,
                    questions: const [],
                    selectedAnswers: const [],
                    selectedMSQAnswers: const [],
                    date: test.date,
                  );
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ResultScreen(result: mockResult),
                    ),
                  );
                },
              )),
        ),
      ],
    );
  }
}
