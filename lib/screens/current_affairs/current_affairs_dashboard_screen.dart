import 'package:flutter/material.dart';
import '../../models/practice_mode.dart';
import '../../models/question.dart';
import '../../models/subject.dart';
import '../../services/bookmark_service.dart';
import '../../services/current_affairs_service.dart';
import '../../services/mistake_service.dart';
import '../bookmarks_screen.dart';
import '../mistakes_screen.dart';
import '../question_practice_screen.dart';

class CurrentAffairsDashboardScreen extends StatefulWidget {
  final Subject? subject;

  const CurrentAffairsDashboardScreen({
    super.key,
    this.subject,
  });

  @override
  State<CurrentAffairsDashboardScreen> createState() => _CurrentAffairsDashboardScreenState();
}

class _CurrentAffairsDashboardScreenState extends State<CurrentAffairsDashboardScreen> {
  bool _isLoading = true;
  bool _isSyncing = false;
  CurrentAffairsStats? _stats;
  List<Question> _allQuestions = [];
  List<Question> _filteredQuestions = [];

  String _selectedMonth = 'All';
  String _selectedCategory = 'All';

  int _localVersion = 1;
  DateTime? _lastSyncDate;

  final Map<String, IconData> _categoryIcons = {
    'ગુજરાત રાજ્યના વર્તમાન પ્રવાહો': Icons.location_city,
    'ભારતના રાષ્ટ્રીય વર્તમાન પ્રવાહો': Icons.flag,
    'આંતરરાષ્ટ્રીય વર્તમાન પ્રવાહો': Icons.public,
    'સરકારી યોજનાઓ અને નીતિઓ': Icons.policy,
    'અર્થતંત્ર અને બજેટ': Icons.account_balance,
    'વિજ્ઞાન અને ટેકનોલોજી': Icons.biotech,
    'રમતગમત અને ટુર્નામેન્ટ': Icons.sports_cricket,
    'પુરસ્કારો અને સન્માન': Icons.emoji_events,
    'મહત્વની નિમણૂકો અને હોદ્દાઓ': Icons.badge,
    'અહેવાલો અને સૂચકાંક': Icons.analytics,
  };

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      final questions = await CurrentAffairsService.loadAllQuestions();
      final stats = await CurrentAffairsService.getStats();
      final version = await CurrentAffairsService.getLocalVersion();
      final syncDate = await CurrentAffairsService.getLastSyncDate();

      if (!mounted) return;

      setState(() {
        _allQuestions = questions;
        _stats = stats;
        _localVersion = version;
        _lastSyncDate = syncDate;
        _applyFilters(questions);
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading Current Affairs dashboard: $e');
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  void _applyFilters(List<Question> questions) {
    var result = List<Question>.from(questions);

    if (_selectedMonth != 'All') {
      final mLower = _selectedMonth.toLowerCase();
      result = result.where((q) {
        final text = '${q.examSource} ${q.explanation} ${q.question}'.toLowerCase();
        return text.contains(mLower);
      }).toList();
    }

    if (_selectedCategory != 'All') {
      final cLower = _selectedCategory.toLowerCase();
      result = result.where((q) {
        final sub = q.subTopic.toLowerCase();
        return sub == cLower || sub.contains(cLower) || cLower.contains(sub);
      }).toList();
    }

    _filteredQuestions = result;
  }

  Future<void> _handleManualSync() async {
    setState(() => _isSyncing = true);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Checking remote Current Affairs updates...'),
        duration: Duration(seconds: 2),
      ),
    );

    final updated = await CurrentAffairsService.checkAndApplyRemoteUpdate();

    if (!mounted) return;

    setState(() => _isSyncing = false);

    if (updated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ New Current Affairs content downloaded and activated!'),
          backgroundColor: Colors.green,
        ),
      );
      await _loadData();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Current Affairs content is up to date.'),
        ),
      );
    }
  }

  void _openPractice({
    required List<Question> questions,
    required String title,
    required PracticeConfig config,
  }) {
    if (questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('આ Filter માટે કોઈ પ્રશ્નો મળ્યા નથી.')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuestionPracticeScreen(
          questions: questions,
          subject: 'Current Affairs',
          subTopic: title,
          config: config,
        ),
      ),
    ).then((_) => _loadData());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Current Affairs (વર્તમાન પ્રવાહો)'),
        actions: [
          IconButton(
            icon: _isSyncing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                : const Icon(Icons.sync),
            tooltip: 'Check Content Updates',
            onPressed: _isSyncing ? null : _handleManualSync,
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
                  // Overview Stats Header
                  _buildStatsHeader(),
                  const SizedBox(height: 16),

                  // Quick Practice Buttons Card
                  _buildQuickActionCard(),
                  const SizedBox(height: 16),

                  // Month Selector Section
                  _buildMonthSelector(),
                  const SizedBox(height: 16),

                  // Category Grid Section
                  _buildCategoryGrid(),
                  const SizedBox(height: 16),

                  // Sync Status & Version Card
                  _buildSyncStatusCard(),
                ],
              ),
            ),
    );
  }

  Widget _buildStatsHeader() {
    final stats = _stats;
    if (stats == null) return const SizedBox.shrink();

    final accuracy = stats.attemptedQuestions > 0
        ? ((stats.correctAnswers / stats.attemptedQuestions) * 100).toStringAsFixed(1)
        : '0.0';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Current Affairs 2026',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'June 1, 2026 – November 27, 2026',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'v$_localVersion.0',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatMetric('${stats.totalQuestions}', 'Total MCQs', Icons.quiz),
              _buildStatMetric('${stats.attemptedQuestions}', 'Attempted', Icons.task_alt),
              _buildStatMetric('${stats.unattemptedQuestions}', 'Unattempted', Icons.pending_actions),
              _buildStatMetric('$accuracy%', 'Accuracy', Icons.insights),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatMetric(String value, String label, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 11),
        ),
      ],
    );
  }

  Widget _buildQuickActionCard() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Quick Practice & Revision',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    icon: Icons.all_inclusive,
                    color: Colors.blue,
                    label: 'All Practice (${_filteredQuestions.length})',
                    onTap: () => _openPractice(
                      questions: _filteredQuestions,
                      title: 'Current Affairs Practice',
                      config: PracticeConfig.practice,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildActionButton(
                    icon: Icons.timer,
                    color: Colors.orange.shade800,
                    label: 'Mock Test',
                    onTap: () => _openPractice(
                      questions: _filteredQuestions,
                      title: 'Current Affairs Mock Test',
                      config: PracticeConfig.subjectTest,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    icon: Icons.bookmark_added,
                    color: Colors.purple,
                    label: 'Bookmarks',
                    onTap: () async {
                      final caBookmarks = await BookmarkService.loadBookmarks();
                      final filtered = caBookmarks.where((q) =>
                        q.subject == 'Current Affairs' || q.subject == 'સામાન્ય વર્તમાન પ્રવાહો'
                      ).toList();

                      if (!mounted) return;
                      if (filtered.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Current Affairs માટે કોઈ Bookmark મળ્યા નથી.')),
                        );
                        return;
                      }
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const BookmarksScreen()),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildActionButton(
                    icon: Icons.build_circle,
                    color: Colors.red.shade700,
                    label: 'Mistake Notebook',
                    onTap: () async {
                      final caMistakes = await MistakeService.loadMistakes();
                      final filtered = caMistakes.where((m) =>
                        m.subject == 'Current Affairs' || m.subject == 'સામાન્ય વર્તમાન પ્રવાહો'
                      ).toList();

                      if (!mounted) return;
                      if (filtered.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Current Affairs માટે કોઈ ભુલો (Mistakes) નોંધાયેલ નથી.')),
                        );
                        return;
                      }
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const MistakesScreen()),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
  }) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withValues(alpha: 0.1),
        foregroundColor: color,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _buildMonthSelector() {
    final months = ['All', ...CurrentAffairsService.availableMonths];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Filter by Month',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 40,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: months.length,
            itemBuilder: (context, index) {
              final m = months[index];
              final isSelected = _selectedMonth == m;
              final count = m == 'All'
                  ? _allQuestions.length
                  : (_stats?.monthQuestionCounts[m] ?? 0);

              return Container(
                margin: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  selected: isSelected,
                  label: Text('$m ($count)'),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.black87,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 12,
                  ),
                  selectedColor: const Color(0xFF1E3A8A),
                  backgroundColor: Colors.grey.shade100,
                  onSelected: (selected) {
                    setState(() {
                      _selectedMonth = m;
                      _applyFilters(_allQuestions);
                    });
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Categories',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            if (_selectedCategory != 'All')
              TextButton(
                onPressed: () {
                  setState(() {
                    _selectedCategory = 'All';
                    _applyFilters(_allQuestions);
                  });
                },
                child: const Text('Reset Category', style: TextStyle(fontSize: 12)),
              ),
          ],
        ),
        const SizedBox(height: 8),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: CurrentAffairsService.availableCategories.length,
          itemBuilder: (context, index) {
            final cat = CurrentAffairsService.availableCategories[index];
            final isSelected = _selectedCategory == cat;
            final count = _stats?.categoryQuestionCounts[cat] ?? 0;
            final icon = _categoryIcons[cat] ?? Icons.category;

            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              elevation: isSelected ? 3 : 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: isSelected ? const Color(0xFF1E3A8A) : Colors.grey.shade200,
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: isSelected ? const Color(0xFF1E3A8A) : Colors.blue.shade50,
                  child: Icon(icon, color: isSelected ? Colors.white : const Color(0xFF1E3A8A), size: 20),
                ),
                title: Text(
                  cat,
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                    fontSize: 14,
                    color: isSelected ? const Color(0xFF1E3A8A) : Colors.black87,
                  ),
                ),
                subtitle: Text('$count MCQs Available', style: const TextStyle(fontSize: 12)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '$count',
                        style: const TextStyle(
                          color: Color(0xFF1E3A8A),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.chevron_right, size: 20),
                  ],
                ),
                onTap: () async {
                  setState(() {
                    _selectedCategory = cat;
                    _applyFilters(_allQuestions);
                  });

                  final catQuestions = await CurrentAffairsService.loadQuestionsByCategory(cat);
                  _openPractice(
                    questions: catQuestions,
                    title: cat,
                    config: PracticeConfig.practice,
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSyncStatusCard() {
    final syncStr = _lastSyncDate != null
        ? '${_lastSyncDate!.day}/${_lastSyncDate!.month}/${_lastSyncDate!.year} ${_lastSyncDate!.hour}:${_lastSyncDate!.minute}'
        : 'Bundled Local Content';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_done, color: Colors.green, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Auto-Sync & Offline Status',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 2),
                Text(
                  'Last Checked: $syncStr • Content Ver: v$_localVersion.0',
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 11),
                ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: _isSyncing ? null : _handleManualSync,
            style: OutlinedButton.styleFrom(
              visualDensity: VisualDensity.compact,
            ),
            child: const Text('Check Sync', style: TextStyle(fontSize: 11)),
          ),
        ],
      ),
    );
  }
}
