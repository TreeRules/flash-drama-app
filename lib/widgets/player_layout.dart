import 'dart:async';

import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/app_theme.dart';
import 'network_image_view.dart';

class PlayerLayout extends StatefulWidget {
  const PlayerLayout({
    super.key,
    required this.playUrl,
    this.coverUrl = '',
    this.title = '',
    this.aspectRatio = 16 / 9,
    this.playing = true,
    this.playbackSpeed = 1,
    this.seekController,
    this.onSeekProgressChanged,
    this.onEnded,
  });

  final String playUrl;
  final String coverUrl;
  final String title;
  final double aspectRatio;
  final bool playing;
  final double playbackSpeed;
  final PlayerSeekController? seekController;
  final ValueChanged<PlayerSeekProgress>? onSeekProgressChanged;
  final VoidCallback? onEnded;

  @override
  State<PlayerLayout> createState() => _PlayerLayoutState();
}

class PlayerSeekProgress {
  const PlayerSeekProgress({
    required this.visible,
    required this.position,
    required this.duration,
    this.dragging = false,
  });

  const PlayerSeekProgress.hidden()
    : visible = false,
      position = Duration.zero,
      duration = Duration.zero,
      dragging = false;

  final bool visible;
  final Duration position;
  final Duration duration;
  final bool dragging;

  double get value {
    if (duration <= Duration.zero) {
      return 0;
    }
    return (position.inMilliseconds / duration.inMilliseconds).clamp(0, 1);
  }
}

class PlayerSeekController {
  _PlayerLayoutState? _state;

  void _attach(_PlayerLayoutState state) {
    _state = state;
  }

  void _detach(_PlayerLayoutState state) {
    if (_state == state) {
      _state = null;
    }
  }

  void beginSeek() => _state?._beginExternalSeek();

  void updateSeek(double value) => _state?._updateExternalSeek(value);

  Future<void> endSeek() async => _state?._endExternalSeek();

  void cancelSeek() => _state?._cancelExternalSeek();
}

class PlayerSeekGestureRegion extends StatefulWidget {
  const PlayerSeekGestureRegion({
    super.key,
    required this.seekController,
    required this.child,
    this.onTap,
  });

  final PlayerSeekController? seekController;
  final Widget child;
  final VoidCallback? onTap;

  @override
  State<PlayerSeekGestureRegion> createState() =>
      _PlayerSeekGestureRegionState();
}

class _PlayerSeekGestureRegionState extends State<PlayerSeekGestureRegion> {
  bool _dragging = false;
  Offset? _downPosition;

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (event) {
        _downPosition = event.position;
        widget.seekController?.beginSeek();
        _dragging = true;
        _updateSeek(event.position);
      },
      onPointerMove: (event) {
        if (_downPosition == null) {
          return;
        }
        _updateSeek(event.position);
      },
      onPointerUp: (_) {
        if (_dragging) {
          widget.seekController?.endSeek();
        } else {
          widget.onTap?.call();
        }
        _downPosition = null;
        _dragging = false;
      },
      onPointerCancel: (_) {
        if (_dragging) {
          widget.seekController?.cancelSeek();
        }
        _downPosition = null;
        _dragging = false;
      },
      child: widget.child,
    );
  }

  void _updateSeek(Offset globalPosition) {
    final box = context.findRenderObject() as RenderBox?;
    final width = box?.size.width ?? 0;
    if (box == null || width <= 0) {
      return;
    }
    final local = box.globalToLocal(globalPosition);
    widget.seekController?.updateSeek((local.dx / width).clamp(0, 1));
  }
}

class PlayerSeekBar extends StatelessWidget {
  const PlayerSeekBar({
    super.key,
    required this.progress,
    this.seekController,
    this.onTap,
    this.height = 3,
    this.color = AppTheme.brandRed,
  });

  final PlayerSeekProgress progress;
  final PlayerSeekController? seekController;
  final VoidCallback? onTap;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return _PlayerSeekBarBody(
      progress: progress,
      seekController: seekController,
      onTap: onTap,
      height: height,
      color: color,
    );
  }
}

class _PlayerSeekBarBody extends StatefulWidget {
  const _PlayerSeekBarBody({
    required this.progress,
    required this.seekController,
    required this.onTap,
    required this.height,
    required this.color,
  });

  final PlayerSeekProgress progress;
  final PlayerSeekController? seekController;
  final VoidCallback? onTap;
  final double height;
  final Color color;

  @override
  State<_PlayerSeekBarBody> createState() => _PlayerSeekBarBodyState();
}

class _PlayerSeekBarBodyState extends State<_PlayerSeekBarBody> {
  static const double _tapSlop = 3;

  bool _dragging = false;
  double? _previewValue;
  Offset? _downPosition;

  @override
  Widget build(BuildContext context) {
    final dragging = _dragging || widget.progress.dragging;
    final value = _previewValue ?? widget.progress.value;
    final previewPosition = Duration(
      milliseconds: (widget.progress.duration.inMilliseconds * value).round(),
    );
    final child = SizedBox(
      height: dragging ? 32 : 20,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          if (dragging)
            Positioned(
              bottom: 10,
              child: Text(
                '${_formatDuration(previewPosition)} / ${_formatDuration(widget.progress.duration)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: value,
                minHeight: widget.height,
                backgroundColor: Colors.white.withValues(alpha: 0.22),
                valueColor: AlwaysStoppedAnimation<Color>(widget.color),
              ),
            ),
          ),
        ],
      ),
    );

    final seekController = widget.seekController;
    if (seekController == null) {
      return child;
    }
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (event) {
        _downPosition = event.position;
        seekController.beginSeek();
        _updateFromGlobalPosition(event.position, context);
      },
      onPointerMove: (event) =>
          _updateFromGlobalPosition(event.position, context),
      onPointerUp: (event) {
        final downPosition = _downPosition;
        final isTap = downPosition != null &&
            (event.position - downPosition).distance <= _tapSlop;
        _downPosition = null;
        if (isTap && widget.onTap != null) {
          seekController.cancelSeek();
          widget.onTap?.call();
        } else {
          seekController.endSeek();
        }
        if (mounted) {
          setState(() {
            _dragging = false;
            _previewValue = null;
          });
        }
      },
      onPointerCancel: (_) {
        _downPosition = null;
        if (mounted) {
          setState(() {
            _dragging = false;
            _previewValue = null;
          });
        }
        seekController.cancelSeek();
      },
      child: child,
    );
  }

  void _updateFromGlobalPosition(Offset position, BuildContext context) {
    final box = context.findRenderObject() as RenderBox?;
    final width = box?.size.width ?? 0;
    if (box == null || width <= 0) {
      return;
    }
    final local = box.globalToLocal(position);
    final value = (local.dx / width).clamp(0.0, 1.0);
    setState(() {
      _dragging = true;
      _previewValue = value;
    });
    widget.seekController?.updateSeek(value);
  }
}

class _PlayerLayoutState extends State<PlayerLayout> {
  VideoPlayerController? _videoController;
  ChewieController? _chewieController;
  bool _initializing = false;
  bool _seeking = false;
  bool _wasPlayingBeforeSeek = false;
  String _activeUrl = '';
  Duration _seekStartPosition = Duration.zero;
  Duration _seekPreviewPosition = Duration.zero;
  int _lastEmittedPositionMs = -100000;
  bool _endedNotified = false;

  @override
  void initState() {
    super.initState();
    widget.seekController?._attach(this);
    _setup();
  }

  @override
  void didUpdateWidget(covariant PlayerLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.seekController != widget.seekController) {
      oldWidget.seekController?._detach(this);
      widget.seekController?._attach(this);
    }
    if (oldWidget.playUrl != widget.playUrl) {
      _setup();
    } else if (oldWidget.playing != widget.playing ||
        oldWidget.playbackSpeed != widget.playbackSpeed) {
      _syncPlayback();
    }
  }

  @override
  void dispose() {
    widget.seekController?._detach(this);
    _disposeControllers();
    super.dispose();
  }

  Future<void> _setup() async {
    _disposeControllers();
    _lastEmittedPositionMs = -100000;
    _endedNotified = false;
    _activeUrl = AppConstants.resolveResourceUrl(widget.playUrl);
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
        autoPlay: widget.playing,
        looping: false,
        allowFullScreen: false,
        showControls: false,
        showControlsOnInitialize: false,
        aspectRatio: widget.aspectRatio,
      );
      if (!mounted ||
          AppConstants.resolveResourceUrl(widget.playUrl) != _activeUrl) {
        await videoController.dispose();
        chewieController.dispose();
        return;
      }
      videoController.addListener(_handleVideoProgress);
      setState(() {
        _videoController = videoController;
        _chewieController = chewieController;
        _initializing = false;
      });
      _syncPlayback();
      _emitCurrentProgress();
    } catch (_) {
      if (mounted) {
        setState(() => _initializing = false);
      }
    }
  }

  void _disposeControllers() {
    _chewieController?.dispose();
    _videoController?.removeListener(_handleVideoProgress);
    _videoController?.dispose();
    _chewieController = null;
    _videoController = null;
  }

  void _syncPlayback() {
    final controller = _videoController;
    if (controller == null || !controller.value.isInitialized) {
      return;
    }
    controller.setPlaybackSpeed(widget.playbackSpeed);
    widget.playing ? controller.play() : controller.pause();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SizedBox(
          width: constraints.maxWidth,
          height: constraints.maxHeight,
          child: FittedBox(
            fit: BoxFit.cover,
            clipBehavior: Clip.hardEdge,
            child: SizedBox(
              width: constraints.maxWidth,
              height: constraints.maxWidth / widget.aspectRatio,
              child: Container(
                color: Colors.black,
                child: _buildContent(context),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildContent(BuildContext context) {
    final controller = _chewieController;
    if (controller != null) {
      return Chewie(controller: controller);
    }
    if (widget.playUrl.isEmpty) {
      return Stack(
        fit: StackFit.expand,
        children: [
          NetworkImageView(url: widget.coverUrl, borderRadius: 0),
          Container(color: Colors.black.withValues(alpha: 0.18)),
        ],
      );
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

  void _beginExternalSeek() {
    final controller = _videoController;
    if (!_canSeek(controller)) {
      return;
    }
    _wasPlayingBeforeSeek = widget.playing;
    _seekStartPosition = controller!.value.position;
    _seekPreviewPosition = _seekStartPosition;
    controller.pause();
    _seeking = true;
    _emitSeekProgress(visible: true);
  }

  void _updateExternalSeek(double value) {
    final controller = _videoController;
    if (!_seeking || !_canSeek(controller)) {
      return;
    }
    final duration = controller!.value.duration;
    final clamped = (duration.inMilliseconds * value).round().clamp(
      0,
      duration.inMilliseconds,
    );
    _seekPreviewPosition = Duration(milliseconds: clamped);
    _emitSeekProgress(visible: true);
  }

  Future<void> _endExternalSeek() async {
    final controller = _videoController;
    if (!_seeking || !_canSeek(controller)) {
      _cancelExternalSeek();
      return;
    }
    final target = _seekPreviewPosition;
    final shouldResume = _wasPlayingBeforeSeek && widget.playing;
    _endedNotified = false;
    _seeking = false;
    _emitSeekPreview(dragging: false);
    try {
      await controller!.seekTo(target);
      if (shouldResume) {
        await controller.play();
      }
      _emitCurrentProgress(force: true);
    } catch (_) {
      if (shouldResume) {
        await controller!.play();
      }
    }
  }

  void _cancelExternalSeek() {
    final controller = _videoController;
    if (controller != null && _wasPlayingBeforeSeek && widget.playing) {
      controller.play();
    }
    _seeking = false;
    _emitSeekPreview(dragging: false);
  }

  bool _canSeek(VideoPlayerController? controller) {
    if (controller == null || !controller.value.isInitialized) {
      return false;
    }
    final duration = controller.value.duration;
    return duration > Duration.zero;
  }

  void _emitSeekProgress({required bool visible}) {
    _emitSeekPreview(dragging: _seeking);
  }

  void _emitSeekPreview({required bool dragging}) {
    widget.onSeekProgressChanged?.call(
      PlayerSeekProgress(
        visible: true,
        position: _seekPreviewPosition,
        duration: _videoController?.value.duration ?? Duration.zero,
        dragging: dragging,
      ),
    );
  }

  void _handleVideoProgress() {
    if (_seeking) {
      return;
    }
    _emitCurrentProgress();
    _notifyEndedIfNeeded();
  }

  void _emitCurrentProgress({bool force = false}) {
    final controller = _videoController;
    if (!_canSeek(controller)) {
      return;
    }
    final position = controller!.value.position;
    final positionMs = position.inMilliseconds;
    if (!force && (positionMs - _lastEmittedPositionMs).abs() < 180) {
      return;
    }
    _lastEmittedPositionMs = positionMs;
    widget.onSeekProgressChanged?.call(
      PlayerSeekProgress(
        visible: true,
        position: position,
        duration: controller.value.duration,
        dragging: false,
      ),
    );
  }

  void _notifyEndedIfNeeded() {
    final controller = _videoController;
    if (!_canSeek(controller) || _endedNotified) {
      return;
    }
    final value = controller!.value;
    final duration = value.duration;
    final remaining = duration - value.position;
    final completed =
        value.position >= duration || remaining.inMilliseconds <= 350;
    if (!completed) {
      return;
    }
    _endedNotified = true;
    widget.onEnded?.call();
  }
}

String _formatDuration(Duration duration) {
  final minutes = duration.inMinutes;
  final seconds = duration.inSeconds.remainder(60);
  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}
