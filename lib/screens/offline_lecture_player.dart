import 'package:flutter/material.dart';
import 'package:hammesh_aae/screens/lecture_video_player_screen.dart';

/// Reusable Widget wrapper for playing offline lecture videos (Assets/File/Network).
class OfflineLecturePlayer extends StatelessWidget {
  final String videoAssetPath;
  final String topicTitle;
  final String? topicId;
  final bool isNetworkUrl;

  const OfflineLecturePlayer({
    super.key,
    required this.videoAssetPath,
    required this.topicTitle,
    this.topicId,
    this.isNetworkUrl = false,
  });

  @override
  Widget build(BuildContext context) {
    return LectureVideoPlayerScreen(
      videoPath: videoAssetPath,
      title: topicTitle,
      topicId: topicId,
      isNetworkUrl: isNetworkUrl,
    );
  }
}
