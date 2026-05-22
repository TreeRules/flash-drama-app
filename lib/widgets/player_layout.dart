import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../core/constants/app_theme.dart';
import 'network_image_view.dart';

class PlayerLayout extends StatefulWidget {
  const PlayerLayout({
    super.key,
    required this.playUrl,
    this.coverUrl = '',
    this.title = '',
    this.aspectRatio = 16 / 9,
  });

  final String playUrl;
  final String coverUrl;
  final String title;
  final double aspectRatio;

  @override
  State<PlayerLayout> createState() => _PlayerLayoutState();
}

class _PlayerLayoutState extends State<PlayerLayout> {
  VideoPlayerController? _videoController;
  ChewieController? _chewieController;
  bool _initializing = false;
  String _activeUrl = '';

  @override
  void initState() {
    super.initState();
    _setup();
  }

  @override
  void didUpdateWidget(covariant PlayerLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.playUrl != widget.playUrl) {
      _setup();
    }
  }

  @override
  void dispose() {
    _disposeControllers();
    super.dispose();
  }

  Future<void> _setup() async {
    _disposeControllers();
    _activeUrl = widget.playUrl;
    if (_activeUrl.isEmpty) {
      setState(() {});
      return;
    }
    setState(() => _initializing = true);
    try {
      final videoController = VideoPlayerController.networkUrl(
        Uri.parse(_activeUrl),
      );
      await videoController.initialize();
      final chewieController = ChewieController(
        videoPlayerController: videoController,
        autoPlay: true,
        looping: false,
        allowFullScreen: false,
        showControlsOnInitialize: true,
        aspectRatio: widget.aspectRatio,
      );
      if (!mounted || widget.playUrl != _activeUrl) {
        await videoController.dispose();
        chewieController.dispose();
        return;
      }
      setState(() {
        _videoController = videoController;
        _chewieController = chewieController;
        _initializing = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _initializing = false);
      }
    }
  }

  void _disposeControllers() {
    _chewieController?.dispose();
    _videoController?.dispose();
    _chewieController = null;
    _videoController = null;
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: widget.aspectRatio,
      child: Container(color: Colors.black, child: _buildContent(context)),
    );
  }

  Widget _buildContent(BuildContext context) {
    final controller = _chewieController;
    if (controller != null) {
      return Chewie(controller: controller);
    }
    if (_initializing) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        NetworkImageView(url: widget.coverUrl, borderRadius: 0),
        Container(color: Colors.black.withValues(alpha: 0.42)),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.play_circle_outline,
                color: Colors.white,
                size: 52,
              ),
              const SizedBox(height: 8),
              Text(
                widget.playUrl.isEmpty ? '播放地址待后端返回' : '视频初始化失败',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppTheme.background),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
