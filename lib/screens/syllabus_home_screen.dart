import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/youtube_service.dart';

/// Screen listing all GSSSB AAE topics with Search, Subject Filtering, and Completion tracking.
class SyllabusHomeScreen extends StatefulWidget {
  const SyllabusHomeScreen({super.key});

  @override
  State<SyllabusHomeScreen> createState() => _SyllabusHomeScreenState();
}

class _SyllabusHomeScreenState extends State<SyllabusHomeScreen> {
  List<dynamic> _allTopics = [];
  List<dynamic> _filteredTopics = [];
  Set<String> _completedTopics = {};
  Set<String> _subjects = {'All'};
  String _selectedSubject = 'All';
  String _searchQuery = '';
  bool _isLoading = true;
  String? _errorMessage;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSyllabusData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Loads topics dataset from local asset JSON file and refreshes completion progress.
  Future<void> _loadSyllabusData() async {
    try {
      final String response = await rootBundle.loadString('assets/syllabus_data.json');
      final List<dynamic> data = json.decode(response);

      final Set<String> extractedSubjects = {'All'};
      for (var item in data) {
        if (item['subject'] != null && item['subject'].toString().isNotEmpty) {
          extractedSubjects.add(item['subject'].toString());
        }
      }

      if (!mounted) return;
      setState(() {
        _allTopics = data;
        _subjects = extractedSubjects;
        _isLoading = false;
      });
      _applyFilter();
      await _refreshProgress();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = "Failed to load syllabus data: $e";
      });
    }
  }

  /// Refreshes completed topic IDs from SharedPreferences.
  Future<void> _refreshProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final Set<String> completed = {};
      for (var topic in _allTopics) {
        final String topicId = topic['id'] ?? topic['topic_id'] ?? '';
        if (topicId.isNotEmpty && prefs.getBool('completed_$topicId') == true) {
          completed.add(topicId);
        }
      }
      if (!mounted) return;
      setState(() {
        _completedTopics = completed;
      });
    } catch (e) {
      debugPrint("Error refreshing progress: $e");
    }
  }

  /// Filters topics based on active search query and selected subject.
  void _applyFilter() {
    setState(() {
      _filteredTopics = _allTopics.where((topic) {
        final String title = (topic['title'] ?? '').toString().toLowerCase();
        final String subject = (topic['subject'] ?? '').toString();
        final String id = (topic['id'] ?? topic['topic_id'] ?? '').toString().toLowerCase();

        final bool matchesSearch = _searchQuery.isEmpty ||
            title.contains(_searchQuery.toLowerCase()) ||
            id.contains(_searchQuery.toLowerCase()) ||
            subject.toLowerCase().contains(_searchQuery.toLowerCase());

        final bool matchesSubject = _selectedSubject == 'All' || subject == _selectedSubject;

        return matchesSearch && matchesSubject;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final int completedCount = _completedTopics.length;
    final int totalCount = _allTopics.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('AAE Mechanical Master Blueprint'),
        backgroundColor: Colors.blueGrey[900],
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      backgroundColor: Colors.grey[100],
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : Column(
                  children: [
                    // Search & Progress Counter Header
                    Container(
                      color: Colors.blueGrey[900],
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Column(
                        children: [
                          // Search Input Bar
                          TextField(
                            controller: _searchController,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              hintText: 'Search topic or formula...',
                              hintStyle: TextStyle(color: Colors.grey[400]),
                              prefixIcon: const Icon(Icons.search, color: Colors.white70),
                              suffixIcon: _searchQuery.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear, color: Colors.white70),
                                      onPressed: () {
                                        _searchController.clear();
                                        _searchQuery = '';
                                        _applyFilter();
                                      },
                                    )
                                  : null,
                              filled: true,
                              fillColor: Colors.white12,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            onChanged: (value) {
                              _searchQuery = value;
                              _applyFilter();
                            },
                          ),
                          const SizedBox(height: 12),
                          // Progress Counter Row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Progress: $completedCount / $totalCount Completed",
                                style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold),
                              ),
                              Text(
                                totalCount > 0 ? "${((completedCount / totalCount) * 100).toStringAsFixed(0)}%" : "0%",
                                style: const TextStyle(color: Colors.greenAccent, fontSize: 14, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Subject Filter Category Chips
                    if (_subjects.length > 1)
                      Container(
                        height: 50,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          children: _subjects.map((subject) {
                            final bool isSelected = _selectedSubject == subject;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                label: Text(subject),
                                selected: isSelected,
                                selectedColor: Colors.blueGrey[800],
                                labelStyle: TextStyle(
                                  color: isSelected ? Colors.white : Colors.black87,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                ),
                                onSelected: (selected) {
                                  setState(() {
                                    _selectedSubject = subject;
                                  });
                                  _applyFilter();
                                },
                              ),
                            );
                          }).toList(),
                        ),
                      ),

                    // Topics List View
                    Expanded(
                      child: _filteredTopics.isEmpty
                          ? const Center(
                              child: Text("No matching topics found."),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(12),
                              itemCount: _filteredTopics.length,
                              itemBuilder: (context, index) {
                                final topic = _filteredTopics[index];
                                final String topicId = topic['id'] ?? topic['topic_id'] ?? 'topic_$index';
                                final String title = topic['title'] ?? 'Unknown Topic';
                                final String subject = topic['subject'] ?? 'Subject ID: $topicId';
                                final bool isCompleted = _completedTopics.contains(topicId);

                                return Card(
                                  elevation: 2,
                                  margin: const EdgeInsets.only(bottom: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    leading: CircleAvatar(
                                      backgroundColor: isCompleted ? Colors.green.shade700 : Colors.blueGrey[700],
                                      child: Icon(
                                        isCompleted ? Icons.check : Icons.play_arrow,
                                        color: Colors.white,
                                      ),
                                    ),
                                    title: Text(
                                      title,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        decoration: isCompleted ? TextDecoration.lineThrough : null,
                                        color: isCompleted ? Colors.grey[700] : Colors.black87,
                                      ),
                                    ),
                                    subtitle: Text(
                                      subject,
                                      style: TextStyle(color: Colors.grey[600]),
                                    ),
                                    trailing: isCompleted
                                        ? const Icon(Icons.check_circle, color: Colors.green, size: 28)
                                        : const Icon(Icons.chevron_right, color: Colors.blueGrey),
                                    onTap: () async {
                                      final videos = await YouTubeService.getTopicVideos(subject, title);
                                      if (videos.isNotEmpty) {
                                        await YouTubeService.launchTopicVideo(videos.first.url);
                                      } else if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('$title વિડીયો ટૂંક સમયમાં ઉમેરવામાં આવશે.')),
                                        );
                                      }
                                      _refreshProgress();
                                    },
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
    );
  }
}
