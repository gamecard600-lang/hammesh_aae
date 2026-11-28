import 'package:flutter/material.dart';
import '../models/subject.dart';
import '../models/question.dart';
import '../models/practice_mode.dart';
import '../services/question_service.dart';
import 'question_practice_screen.dart';
import 'study_material/concept_story_screen.dart';

class TopicScreen extends StatefulWidget {
  final Subject subject;

  const TopicScreen({
    super.key,
    required this.subject,
  });

  @override
  State<TopicScreen> createState() => _TopicScreenState();
}

class _TopicScreenState extends State<TopicScreen> {
  List<String> subTopics = [];
  Map<String, List<Question>> topicQuestionsMap = {};
  List<Question> allQuestions = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadSubTopics();
  }

  Future<void> loadSubTopics() async {
    final questions = await QuestionService.loadQuestionsBySubject(widget.subject.name);
    
    final Map<String, List<Question>> tMap = {};
    for (var q in questions) {
      final topic = q.subTopic.trim().isNotEmpty ? q.subTopic.trim() : 'General Topic';
      tMap.putIfAbsent(topic, () => []).add(q);
    }

    final topics = tMap.keys.toList()..sort();

    setState(() {
      allQuestions = questions;
      topicQuestionsMap = tMap;
      subTopics = topics;
      isLoading = false;
    });
  }

  void openPractice(List<Question> questions, String? subTopic, PracticeConfig config) {
    if (questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('આ ટોપિક માટે પ્રશ્નો ઉપલબ્ધ નથી.')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuestionPracticeScreen(
          questions: questions,
          subject: widget.subject.name,
          subTopic: subTopic,
          config: config,
        ),
      ),
    );
  }

  List<Question> get _allSubjectPyqs =>
      allQuestions.where((q) => q.isPYQ && !q.isExpectedQuestion).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.subject.name),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (allQuestions.isNotEmpty) ...[
                  Card(
                    color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.2),
                    margin: const EdgeInsets.only(bottom: 20),
                    child: Column(
                      children: [
                        ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Colors.blue,
                            child: Icon(Icons.all_inclusive, color: Colors.white),
                          ),
                          title: const Text(
                            'All MCQs & PYQs Practice',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          subtitle: Text('${allQuestions.length} Total MCQs & PYQs'),
                          trailing: const Icon(Icons.play_arrow, color: Colors.blue),
                          onTap: () => openPractice(allQuestions, 'All Questions', PracticeConfig.practice),
                        ),
                        if (_allSubjectPyqs.isNotEmpty) ...[
                          const Divider(height: 0),
                          ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.green.shade700,
                              child: const Icon(Icons.verified, color: Colors.white),
                            ),
                            title: const Text(
                              'Subject Genuine PYQs Only',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            subtitle: Text('${_allSubjectPyqs.length} Genuine PYQs (${_allSubjectPyqs.where((q) => q.isVerifiedPyq).length} Verified)'),
                            trailing: const Icon(Icons.history_edu, color: Colors.green),
                            onTap: () => openPractice(_allSubjectPyqs, 'Subject Genuine PYQs', PracticeConfig.practice),
                          ),
                        ],
                        const Divider(height: 0),
                        ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Colors.orange,
                            child: Icon(Icons.timer, color: Colors.white),
                          ),
                          title: const Text(
                            'Full Subject Mock Test',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: const Text('Timer + Negative Marking'),
                          trailing: const Icon(Icons.arrow_forward),
                          onTap: () => openPractice(allQuestions, 'Subject Mock', PracticeConfig.subjectTest),
                        ),
                      ],
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(left: 4, bottom: 8),
                    child: Text(
                      'Syllabus Topics & Integrated PYQs',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey),
                    ),
                  ),
                ],
                if (subTopics.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Text(
                        'આ Subject માટે sub-topics ઉપલબ્ધ નથી.',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  )
                else
                  ...subTopics.map((subTopic) {
                    final tQuestions = topicQuestionsMap[subTopic] ?? [];
                    final pyqList = tQuestions.where((q) => q.isPYQ && !q.isExpectedQuestion).toList();
                    final vCount = pyqList.where((q) => q.isVerifiedPyq).length;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.indigo.shade50,
                            child: Text(
                              '${subTopics.indexOf(subTopic) + 1}',
                              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo.shade800),
                            ),
                          ),
                          title: Text(
                            subTopic,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                Text('${tQuestions.length} Questions', style: const TextStyle(fontSize: 12)),
                                if (pyqList.isNotEmpty)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.green.shade50,
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(color: Colors.green.shade200),
                                    ),
                                    child: Text(
                                      '${pyqList.length} PYQs ($vCount Verified)',
                                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.green.shade900),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (pyqList.isNotEmpty)
                                IconButton(
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                  icon: const Icon(Icons.history_edu, color: Colors.green, size: 20),
                                  tooltip: 'Practice Topic PYQs',
                                  onPressed: () => openPractice(pyqList, '$subTopic (PYQs)', PracticeConfig.practice),
                                ),
                              IconButton(
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                icon: const Icon(Icons.auto_stories, color: Colors.purple, size: 20),
                                tooltip: 'AI Concept Story',
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ConceptStoryScreen(
                                        topic: subTopic,
                                        subject: widget.subject.name,
                                      ),
                                    ),
                                  );
                                },
                              ),
                              IconButton(
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                icon: const Icon(Icons.timer_outlined, color: Colors.orange, size: 20),
                                tooltip: 'Topic Test',
                                onPressed: () => openPractice(tQuestions, subTopic, PracticeConfig.topicTest),
                              ),
                              const Icon(Icons.arrow_forward_ios, size: 14),
                            ],
                          ),
                          onTap: () => openPractice(tQuestions, subTopic, PracticeConfig.practice),
                        ),
                      ),
                    );
                  }),
              ],
            ),
    );
  }
}
