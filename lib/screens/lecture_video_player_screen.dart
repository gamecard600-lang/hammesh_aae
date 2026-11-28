import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Screen to play lecture videos (MP4) from assets, network, or local file system.
class LectureVideoPlayerScreen extends StatefulWidget {
  final String videoPath;
  final String title;
  final String? topicId;
  final bool isNetworkUrl;

  const LectureVideoPlayerScreen({
    super.key,
    required this.videoPath,
    this.title = 'Lecture Video',
    this.topicId,
    this.isNetworkUrl = false,
  });

  @override
  State<LectureVideoPlayerScreen> createState() => _LectureVideoPlayerScreenState();
}

class _LectureVideoPlayerScreenState extends State<LectureVideoPlayerScreen> {
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;

  bool _isLoading = true;
  bool _isCompleted = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // 1. Keep Screen Awake during video playback
    WakelockPlus.enable();

    // 2. Set preferred landscape orientation & immersive sticky mode
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeRight,
      DeviceOrientation.landscapeLeft,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    _initializePlayer();
  }

  /// Bulletproof Windows File Path Resolver: Finds project root or assets dir across debug/release builds.
  File? _resolveWindowsFilePath(String relativePath) {
    // 1. Direct path check
    File f1 = File(relativePath);
    if (f1.existsSync()) return f1;

    // 2. Relative to Directory.current
    File f2 = File('${Directory.current.path}/$relativePath'.replaceAll('/', '\\'));
    if (f2.existsSync()) return f2;

    // 3. Relative to Executable location (Release build data/flutter_assets)
    final String exeDir = File(Platform.resolvedExecutable).parent.path;
    File f3 = File('$exeDir/data/flutter_assets/$relativePath'.replaceAll('/', '\\'));
    if (f3.existsSync()) return f3;

    // 4. Traverse parent directories from Executable location to find project root containing pubspec.yaml
    Directory dir = Directory(exeDir);
    for (int i = 0; i < 6; i++) {
      File pubspec = File('${dir.path}/pubspec.yaml');
      if (pubspec.existsSync()) {
        File candidate = File('${dir.path}/$relativePath'.replaceAll('/', '\\'));
        if (candidate.existsSync()) return candidate;
      }
      Directory parent = dir.parent;
      if (parent.path == dir.path) break;
      dir = parent;
    }

    // 5. Traverse parent directories from Directory.current
    dir = Directory.current;
    for (int i = 0; i < 6; i++) {
      File pubspec = File('${dir.path}/pubspec.yaml');
      if (pubspec.existsSync()) {
        File candidate = File('${dir.path}/$relativePath'.replaceAll('/', '\\'));
        if (candidate.existsSync()) return candidate;
      }
      Directory parent = dir.parent;
      if (parent.path == dir.path) break;
      dir = parent;
    }

    return null;
  }

  Future<void> _initializePlayer() async {
    try {
      if (widget.isNetworkUrl) {
        _videoPlayerController = VideoPlayerController.networkUrl(Uri.parse(widget.videoPath));
      } else if (Platform.isWindows) {
        // Windows Desktop Optimization: Resolve file on disk for WindowsVideoPlayer
        final File? pcVideoFile = _resolveWindowsFilePath(widget.videoPath);

        if (pcVideoFile != null && await pcVideoFile.exists()) {
          debugPrint("💻 Windows Resolved File Path: ${pcVideoFile.path}");
          _videoPlayerController = VideoPlayerController.file(pcVideoFile);
        } else {
          if (!mounted) return;
          setState(() {
            _isLoading = false;
            _errorMessage = "📽️ Video file not found!\n\nTarget Asset Path: ${widget.videoPath}\n\nPlease run 'python tools/auto_master.py' in terminal to render this lecture video.";
          });
          return;
        }
      } else if (widget.videoPath.startsWith('assets/')) {
        // Mobile (Android / iOS): Use standard asset controller
        debugPrint("📱 Mobile Playing Asset: ${widget.videoPath}");
        _videoPlayerController = VideoPlayerController.asset(widget.videoPath);
      } else {
        _videoPlayerController = VideoPlayerController.file(File(widget.videoPath));
      }

      await _videoPlayerController!.initialize();
      _videoPlayerController!.addListener(_checkVideoCompletion);

      if (!mounted) return;

      final primaryColor = Theme.of(context).primaryColor;

      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController!,
        aspectRatio: _videoPlayerController!.value.aspectRatio,
        autoPlay: true,
        looping: false,
        allowFullScreen: true,
        allowMuting: true,
        showControls: true,
        playbackSpeeds: const [0.75, 1.0, 1.25, 1.5, 2.0],
        materialProgressColors: ChewieProgressColors(
          playedColor: primaryColor,
          handleColor: primaryColor,
          backgroundColor: Colors.grey.shade300,
          bufferedColor: Colors.grey.shade400,
        ),
      );

      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = "📽️ વિડિયો લોડ થઈ શક્યો નથી (Video Load Error)\n\n"
            "કારણ: નવી વિડિયો ફાઇલ એપ એસેટ્સમાં અપડેટ થઈ રહી છે.\n"
            "કૃપા કરીને એપને Re-run / Re-install કરો જેથી નવા ૧૬૫ વિડિયોઝ લોડ થઈ જાય.\n\n"
            "વધુ માહિતી: $e";
      });
    }
  }

  void _checkVideoCompletion() {
    if (_videoPlayerController != null && _videoPlayerController!.value.isInitialized) {
      final position = _videoPlayerController!.value.position;
      final duration = _videoPlayerController!.value.duration;

      if (duration.inSeconds > 0 && position.inSeconds >= (duration.inSeconds * 0.95).floor() && !_isCompleted) {
        _isCompleted = true;
        _markVideoAsCompleted();
      }
    }
  }

  Future<void> _markVideoAsCompleted() async {
    if (widget.topicId != null && widget.topicId!.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('completed_${widget.topicId}', true);
      debugPrint("✅ Topic ${widget.topicId} marked as completed in SharedPreferences!");
    }
  }

  @override
  void dispose() {
    // Restore orientation & UI mode on exit
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

    // Disable Wakelock
    WakelockPlus.disable();

    _videoPlayerController?.removeListener(_checkVideoCompletion);
    _videoPlayerController?.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(widget.title, style: const TextStyle(fontSize: 16)),
        backgroundColor: Colors.black.withValues(alpha: 0.5),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Center(
        child: _isLoading
            ? const CircularProgressIndicator()
            : _errorMessage != null
                ? Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.video_library_outlined, color: Colors.orangeAccent, size: 64),
                        const SizedBox(height: 16),
                        Text(
                          _errorMessage!,
                          style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.4),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                : _chewieController != null && _chewieController!.videoPlayerController.value.isInitialized
                    ? AspectRatio(
                        aspectRatio: _videoPlayerController!.value.aspectRatio,
                        child: Chewie(controller: _chewieController!),
                      )
                    : const CircularProgressIndicator(),
      ),
    );
  }
}
