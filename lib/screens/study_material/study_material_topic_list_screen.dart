import 'package:flutter/material.dart';
import '../../models/subject.dart';
import '../../models/study_material.dart';
import '../../models/study_progress.dart';
import '../../services/local_storage_service.dart';
import '../../services/youtube_service.dart';
import 'study_material_screen.dart';
import '../../services/study_material_loader.dart';

class StudyMaterialTopicListScreen extends StatefulWidget {
  final Subject subject;

  const StudyMaterialTopicListScreen({
    super.key,
    required this.subject,
  });

  @override
  State<StudyMaterialTopicListScreen> createState() => _StudyMaterialTopicListScreenState();
}

class _StudyMaterialTopicListScreenState extends State<StudyMaterialTopicListScreen> {
  List<StudyMaterial> materials = [];
  List<StudyProgress> progressList = [];
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      debugPrint(
        'Study Material file: ${widget.subject.jsonFile}',
      );

      final loadedMaterials =
          await StudyMaterialLoader.loadSubject(
        widget.subject.name,
      );

      debugPrint(
        'Study Material count: ${loadedMaterials.length}',
      );

      final loadedProgress =
          await LocalStorageService.loadCombinedStudyProgress();

      if (!mounted) return;

      setState(() {
        materials = loadedMaterials;
        progressList = loadedProgress;
        isLoading = false;
      });
    } catch (e) {
      debugPrint(
        'Study Material ERROR: $e',
      );

      if (!mounted) return;

      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.subject.name),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text('Error: $error', textAlign: TextAlign.center),
                ))
              : materials.isEmpty
                  ? const Center(child: Text('No study material available for this subject.'))
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Card(
                          color: const Color(0xFFFFF5F5),
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(color: Colors.red.shade300, width: 1.2),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                const Icon(Icons.play_circle_fill, color: Colors.red, size: 36),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${widget.subject.name} Full Playlist',
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.redAccent),
                                      ),
                                      const SizedBox(height: 2),
                                      const Text(
                                        'Top Hindi Video Lectures • આખો વિષય યુટ્યુબ માં જુઓ',
                                        style: TextStyle(fontSize: 11, color: Colors.black87),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton.icon(
                                  onPressed: () => YouTubeService.launchSubjectPlaylist(widget.subject.name),
                                  icon: const Icon(Icons.open_in_new, size: 16),
                                  label: const Text('Play'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFFF0000),
                                    foregroundColor: Colors.white,
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...List.generate(materials.length, (index) {
                          final material = materials[index];
                          final isCompleted = progressList.any((p) =>
                              p.subject.trim().toLowerCase() == material.subject.trim().toLowerCase() &&
                              p.topic.trim().toLowerCase() == material.topic.trim().toLowerCase() &&
                              p.completed);

                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              leading: Icon(
                                isCompleted ? Icons.check_circle : Icons.book,
                                color: isCompleted ? Colors.green : Colors.blue,
                              ),
                              title: Text(
                                material.topic,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  decoration: isCompleted ? TextDecoration.lineThrough : null,
                                  color: isCompleted ? Colors.grey : null,
                                ),
                              ),
                              subtitle: Text(material.title),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => StudyMaterialScreen(
                                      material: material,
                                      subjectMaterials: materials,
                                    ),
                                  ),
                                ).then((_) => _loadData());
                              },
                            ),
                          );
                        }),
                      ],
                    ),
    );
  }
}
