import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/nontechnical_subjects.dart';

class YouTubeVideoInfo {
  final String title;
  final String url;
  final String channel;
  final String language;
  final String verifiedDate;

  YouTubeVideoInfo({
    required this.title,
    required this.url,
    required this.channel,
    required this.language,
    required this.verifiedDate,
  });

  factory YouTubeVideoInfo.fromJson(Map<String, dynamic> json) {
    return YouTubeVideoInfo(
      title: (json['title'] as String? ?? 'Educational Video').trim(),
      url: (json['url'] as String? ?? '').trim(),
      channel: (json['channel'] as String? ?? 'YouTube').trim(),
      language: (json['language'] as String? ?? 'Hindi').trim(),
      verifiedDate: (json['verifiedDate'] as String? ?? '').trim(),
    );
  }
}

class YouTubeService {
  static Map<String, dynamic>? _videoCache;

  static final Map<String, String> subjectPlaylists = {
    'Thermodynamics': 'https://www.youtube.com/results?search_query=Thermodynamics+Full+Course+Playlist+Hindi+Mechanical',
    'Fluid Mechanics': 'https://www.youtube.com/results?search_query=Fluid+Mechanics+Full+Course+Playlist+Hindi+Mechanical',
    'Power Engineering': 'https://www.youtube.com/results?search_query=Power+Engineering+Full+Course+Playlist+Hindi+Mechanical',
    'I.C. Engines': 'https://www.youtube.com/results?search_query=IC+Engines+Full+Course+Playlist+Hindi+Mechanical',
    'Refrigeration & Air Conditioning': 'https://www.youtube.com/results?search_query=Refrigeration+Air+Conditioning+Full+Playlist+Hindi+Mechanical',
    'Engineering Mechanics': 'https://www.youtube.com/results?search_query=Engineering+Mechanics+Full+Course+Playlist+Hindi',
    'Mechanics of Materials': 'https://www.youtube.com/results?search_query=Strength+of+Materials+SOM+Full+Course+Playlist+Hindi',
    'Kinematics & Theory of Machines': 'https://www.youtube.com/results?search_query=Theory+of+Machines+TOM+Full+Course+Playlist+Hindi',
    'Engineering Materials': 'https://www.youtube.com/results?search_query=Material+Science+Engineering+Materials+Full+Playlist+Hindi',
    'Manufacturing Processes': 'https://www.youtube.com/results?search_query=Manufacturing+Processes+Production+Full+Course+Playlist+Hindi',
    'Metrology & Inspection': 'https://www.youtube.com/results?search_query=Metrology+and+Inspection+Full+Course+Playlist+Hindi',
    'Computer Integrated Manufacturing': 'https://www.youtube.com/results?search_query=Computer+Integrated+Manufacturing+CIM+Full+Playlist+Hindi',
    'Operations Research': 'https://www.youtube.com/results?search_query=Operations+Research+Full+Course+Playlist+Hindi',
    'Current Trends & Recent Advancements': 'https://www.youtube.com/results?search_query=Mechanical+Engineering+Recent+Advancements+Hindi',
    'ભારતીય બંધારણ': 'https://www.youtube.com/results?search_query=Indian+Constitution+Gujarati+Full+Course',
    'Constitution of India': 'https://www.youtube.com/results?search_query=Indian+Constitution+Gujarati+Full+Course',
  };

  static String getSubjectPlaylistUrl(String subjectName) {
    if (subjectPlaylists.containsKey(subjectName)) {
      return subjectPlaylists[subjectName]!;
    }
    final isNonTech = nonTechnicalSubjects.any(
      (s) => s.name.trim().toLowerCase() == subjectName.trim().toLowerCase(),
    );
    final query = isNonTech
        ? Uri.encodeComponent('$subjectName Full Course Playlist Gujarati')
        : Uri.encodeComponent('$subjectName Full Course Playlist Hindi Mechanical');
    return 'https://www.youtube.com/results?search_query=$query';
  }

  static Future<bool> launchSubjectPlaylist(String subjectName) async {
    final url = getSubjectPlaylistUrl(subjectName);
    return await launchTopicVideo(url);
  }

  static Future<void> _loadCache() async {
    if (_videoCache != null) return;
    try {
      final jsonString = await rootBundle.loadString('assets/topic_videos.json');
      _videoCache = jsonDecode(jsonString) as Map<String, dynamic>;
    } catch (_) {
      _videoCache = {};
    }
  }

  static Future<List<YouTubeVideoInfo>> getTopicVideos(String subject, String subTopic) async {
    await _loadCache();

    List<YouTubeVideoInfo> result = [];
    if (_videoCache != null) {
      final subjData = _videoCache![subject] as Map<String, dynamic>?;
      if (subjData != null) {
        final topicList = subjData[subTopic] as List?;
        if (topicList != null && topicList.isNotEmpty) {
          result = topicList
              .map((e) => YouTubeVideoInfo.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        }
      }
    }

    if (result.isEmpty) {
      final isNonTech = nonTechnicalSubjects.any(
        (s) => s.name.trim().toLowerCase() == subject.trim().toLowerCase(),
      );

      final primaryQuery = isNonTech
          ? Uri.encodeComponent('$subTopic $subject Gujarati Video Lecture')
          : Uri.encodeComponent('$subTopic $subject Best Video Lecture Hindi Mechanical');
      final secondaryQuery = isNonTech
          ? Uri.encodeComponent('$subTopic Gujarati Explanation')
          : Uri.encodeComponent('$subTopic Concept Explanation Hindi');

      result = [
        YouTubeVideoInfo(
          title: '$subTopic - Best Video Lecture',
          url: 'https://www.youtube.com/results?search_query=$primaryQuery',
          channel: isNonTech ? 'Educational Channel' : 'Top Mechanical Hindi Channel',
          language: isNonTech ? 'Gujarati' : 'Hindi',
          verifiedDate: '2026-03-01',
        ),
        YouTubeVideoInfo(
          title: '$subTopic - Concept & Explanation',
          url: 'https://www.youtube.com/results?search_query=$secondaryQuery',
          channel: isNonTech ? 'Educational Channel' : 'Educational Mechanical',
          language: isNonTech ? 'Gujarati' : 'Hindi',
          verifiedDate: '2026-03-01',
        ),
      ];
    }

    return result;
  }

  static Future<bool> launchTopicVideo(String urlString) async {
    final Uri? uri = Uri.tryParse(urlString);
    if (uri == null) return false;

    try {
      if (await canLaunchUrl(uri)) {
        return await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
      return await launchUrl(uri, mode: LaunchMode.platformDefault);
    } catch (_) {
      return false;
    }
  }
}
