import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/pyq_paper.dart';
import '../models/question.dart';
import '../models/practice_mode.dart';
import 'question_practice_screen.dart';

class PyqListScreen extends StatefulWidget {
  const PyqListScreen({super.key});

  @override
  State<PyqListScreen> createState() => _PyqListScreenState();
}

class _PyqListScreenState extends State<PyqListScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<PyqPaper> _papers = [];
  bool _isLoading = true;

  // Filters
  String _selectedCategory = 'ALL'; // ALL, GSSSB, GWSSB, GPSC, SSC_JE, RRB_JE
  String _selectedYear = 'ALL'; // ALL, 2025, 2024, 2023, 2022, 2021, 2020, 2019
  String _selectedSubject = 'ALL'; // ALL, Thermodynamics, Fluid Mechanics...

  final List<String> _categories = ['ALL', 'GSSSB', 'GWSSB', 'GPSC', 'SSC_JE', 'RRB_JE'];
  final List<String> _years = ['ALL', '2025', '2024', '2023', '2022', '2021', '2020', '2019'];
  final List<String> _subjects = [
    'ALL',
    'Thermodynamics',
    'Fluid Mechanics',
    'Power Engineering',
    'I.C. Engines',
    'Refrigeration & Air Conditioning',
    'Engineering Mechanics',
    'Mechanics of Materials',
    'Kinematics & Theory of Machines',
    'Engineering Materials',
    'Manufacturing Processes',
    'Metrology & Inspection',
    'Computer Integrated Manufacturing',
    'Operations Research',
    'Current Trends & Recent Advancements',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadPyqPapers();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadPyqPapers() async {
    try {
      final jsonString = await rootBundle.loadString('assets/questions/pyq_papers.json');
      final decoded = jsonDecode(jsonString) as List;
      final loaded = decoded.map((e) => PyqPaper.fromJson(Map<String, dynamic>.from(e))).toList();

      if (mounted) {
        setState(() {
          _papers = loaded;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  bool _matchesFilter(PyqPaper paper) {
    if (_selectedCategory != 'ALL' && paper.category.toUpperCase() != _selectedCategory) {
      return false;
    }
    if (_selectedYear != 'ALL' && paper.year.toString() != _selectedYear) {
      return false;
    }
    if (_selectedSubject != 'ALL') {
      final hasSubj = paper.questions.any((q) => q.subject.trim().toLowerCase() == _selectedSubject.toLowerCase());
      if (!hasSubj) return false;
    }
    return true;
  }

  List<PyqPaper> get _filteredPapers => _papers.where(_matchesFilter).toList();

  List<PyqPaper> get _pyqPapers => _filteredPapers
      .where((p) => p.isGenuinePyqPaper && p.questions.isNotEmpty)
      .toList();

  List<PyqPaper> get _modelPapers => _filteredPapers
      .where((p) => p.isModelOrExpected)
      .toList();

  int get _totalPyqQs {
    int sum = 0;
    for (final p in _pyqPapers) {
      sum += p.questions.length;
    }
    return sum;
  }

  int get _totalModelQs {
    int sum = 0;
    for (final p in _filteredPapers.where((p) => p.isModelOrExpected)) {
      sum += p.questions.length;
    }
    return sum;
  }

  void _startPaperTest(PyqPaper paper, {List<Question>? overrideQuestions, String? modeLabel}) {
    final questionsToUse = overrideQuestions ?? paper.questions;
    if (questionsToUse.isEmpty) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuestionPracticeScreen(
          questions: questionsToUse,
          subject: paper.title,
          subTopic: modeLabel ?? (paper.isModelOrExpected ? 'Model Exam Paper' : 'Official PYQ Paper'),
          config: const PracticeConfig(
            mode: PracticeMode.mockTest,
            timerEnabled: true,
            negativeMarking: true,
            instantResult: false,
            durationMinutes: 60,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PYQ & Model Exam Bank'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(
              icon: Icon(Icons.history_edu),
              text: 'PYQ Papers',
            ),
            Tab(
              icon: Icon(Icons.assignment),
              text: 'Model Papers 2026',
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildFilterBar(),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildPyqTabContent(),
                      _buildModelTabContent(),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      color: Colors.indigo.shade50,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            // Category Filter
            _buildDropdownFilter(
              label: 'Exam',
              value: _selectedCategory,
              items: _categories,
              onChanged: (val) {
                if (val != null) setState(() => _selectedCategory = val);
              },
            ),
            const SizedBox(width: 8),

            // Year Filter
            _buildDropdownFilter(
              label: 'Year',
              value: _selectedYear,
              items: _years,
              onChanged: (val) {
                if (val != null) setState(() => _selectedYear = val);
              },
            ),
            const SizedBox(width: 8),

            // Subject Filter
            _buildDropdownFilter(
              label: 'Subject',
              value: _selectedSubject,
              items: _subjects,
              onChanged: (val) {
                if (val != null) setState(() => _selectedSubject = val);
              },
            ),
            const SizedBox(width: 8),

            if (_selectedCategory != 'ALL' || _selectedYear != 'ALL' || _selectedSubject != 'ALL')
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    _selectedCategory = 'ALL';
                    _selectedYear = 'ALL';
                    _selectedSubject = 'ALL';
                  });
                },
                icon: const Icon(Icons.clear_all, size: 16),
                label: const Text('Clear', style: TextStyle(fontSize: 12)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownFilter({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.indigo.shade100, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isDense: true,
          icon: Icon(Icons.arrow_drop_down_rounded, color: Colors.indigo.shade700),
          style: TextStyle(fontSize: 12, color: Colors.indigo.shade900, fontWeight: FontWeight.bold),
          items: items.map((String item) {
            final display = item == 'ALL' ? '$label: All' : (item.length > 20 ? '${item.substring(0, 18)}...' : item);
            return DropdownMenuItem<String>(
              value: item,
              child: Text(display),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildPyqTabContent() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _pyqPapers.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return _buildPyqHeaderCard();
        }
        final paper = _pyqPapers[index - 1];

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.history_edu, color: Colors.indigo, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        paper.title,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Chip(
                      avatar: const Icon(Icons.calendar_today, size: 14),
                      label: Text('${paper.year}'),
                      visualDensity: VisualDensity.compact,
                    ),
                    Chip(
                      avatar: const Icon(Icons.label, size: 14),
                      label: Text(paper.category),
                      visualDensity: VisualDensity.compact,
                    ),
                    Chip(
                      avatar: const Icon(Icons.quiz, size: 14, color: Colors.indigo),
                      label: Text('${paper.questions.length} PYQs'),
                      visualDensity: VisualDensity.compact,
                      backgroundColor: Colors.indigo.shade50,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _startPaperTest(
                      paper,
                      modeLabel: 'Official PYQ Paper',
                    ),
                    icon: const Icon(Icons.play_arrow),
                    label: Text('PYQ ટેસ્ટ શરૂ કરો (${paper.questions.length} Qs)'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo.shade700,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPyqHeaderCard() {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: Colors.indigo.shade50,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.history_edu, color: Colors.indigo.shade800),
                const SizedBox(width: 8),
                Text(
                  'PYQ Papers (અગાઉની પરીક્ષાના પ્રશ્નપત્રો)',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Colors.indigo.shade900,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'GSSSB, GWSSB અને અન્ય પરીક્ષાઓના અધિકૃત પેપર્સના તમામ પ્રશ્નો.',
              style: TextStyle(fontSize: 12, color: Colors.indigo.shade900),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                Chip(
                  avatar: const Icon(Icons.folder, size: 14, color: Colors.indigo),
                  label: Text('${_pyqPapers.length} Papers'),
                  visualDensity: VisualDensity.compact,
                  backgroundColor: Colors.white,
                ),
                Chip(
                  avatar: const Icon(Icons.quiz, size: 14, color: Colors.indigo),
                  label: Text('$_totalPyqQs Questions'),
                  visualDensity: VisualDensity.compact,
                  backgroundColor: Colors.white,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModelTabContent() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _modelPapers.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return _buildModelHeaderCard();
        }
        final paper = _modelPapers[index - 1];

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.assessment, color: Colors.purple, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        paper.title,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Chip(
                      avatar: const Icon(Icons.calendar_today, size: 14),
                      label: Text('${paper.year}'),
                      visualDensity: VisualDensity.compact,
                    ),
                    if (paper.advertisementNo.isNotEmpty)
                      Chip(
                        avatar: const Icon(Icons.label, size: 14),
                        label: Text('Advt: ${paper.advertisementNo}'),
                        visualDensity: VisualDensity.compact,
                      ),
                    Chip(
                      avatar: const Icon(Icons.star, size: 14, color: Colors.purple),
                      label: Text('${paper.totalQuestions} Model Qs'),
                      visualDensity: VisualDensity.compact,
                      backgroundColor: Colors.purple.shade50,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _startPaperTest(paper),
                    icon: const Icon(Icons.play_arrow),
                    label: Text('મોડેલ ટેસ્ટ શરૂ કરો (${paper.totalQuestions} Qs)'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildModelHeaderCard() {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: Colors.purple.shade50,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.stars, color: Colors.purple.shade800),
                const SizedBox(width: 8),
                Text(
                  '2026 Model & Expected Exam Papers',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Colors.purple.shade900,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'આ પ્રશ્નપત્રો ભવિષ્યની GSSSB AAE 7-Dec-2026 પરીક્ષા માટે સંભવિત પ્રેક્ટિસ મોડેલ પેપર્સ છે.',
              style: TextStyle(fontSize: 12, color: Colors.purple.shade900),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                Chip(
                  avatar: const Icon(Icons.folder, size: 14, color: Colors.purple),
                  label: Text('${_modelPapers.length} Model Papers'),
                  visualDensity: VisualDensity.compact,
                  backgroundColor: Colors.white,
                ),
                Chip(
                  avatar: const Icon(Icons.track_changes, size: 14, color: Colors.purple),
                  label: Text('$_totalModelQs Model Questions'),
                  visualDensity: VisualDensity.compact,
                  backgroundColor: Colors.white,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
