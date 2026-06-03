import 'dart:async';

import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/app_theme.dart';
import '../l10n/app_text.dart';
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
    this.onError,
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
  final ValueChanged<String>? onError;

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

  void updateSeek(double value, {bool live = true}) =>
      _state?._updateExternalSeek(value, live: live);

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
    this.onDragStateChanged,
    this.height = 3,
    this.color = AppTheme.brandRed,
  });

  final PlayerSeekProgress progress;
  final PlayerSeekController? seekController;
  final VoidCallback? onTap;
  final ValueChanged<bool>? onDragStateChanged;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return _PlayerSeekBarBody(
      progress: progress,
      seekController: seekController,
      onTap: onTap,
      onDragStateChanged: onDragStateChanged,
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
    required this.onDragStateChanged,
    required this.height,
    required this.color,
  });

  final PlayerSeekProgress progress;
  final PlayerSeekController? seekController;
  final VoidCallback? onTap;
  final ValueChanged<bool>? onDragStateChanged;
  final double height;
  final Color color;

  @override
  State<_PlayerSeekBarBody> createState() => _PlayerSeekBarBodyState();
}

class _PlayerSeekBarBodyState extends State<_PlayerSeekBarBody> {
  static const double _tapSlop = 3;
  static const Duration _liveSeekInterval = Duration(milliseconds: 120);

  bool _dragging = false;
  bool _dragMoved = false;
  double? _previewValue;
  Offset? _downPosition;
  DateTime? _lastLiveSeekAt;

  @override
  Widget build(BuildContext context) {
    final dragging = _dragging || widget.progress.dragging;
    final displayValue = _previewValue ?? widget.progress.value;
    final previewPosition = Duration(
      milliseconds: (widget.progress.duration.inMilliseconds * displayValue)
          .round(),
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
                value: displayValue,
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
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {},
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (event) {
          _downPosition = event.position;
          _dragMoved = false;
          _lastLiveSeekAt = null;
        },
        onPointerMove: (event) {
          final downPosition = _downPosition;
          if (downPosition == null) {
            return;
          }
          if (!_dragMoved &&
              (event.position - downPosition).distance > _tapSlop) {
            _dragMoved = true;
            widget.onDragStateChanged?.call(true);
            seekController.beginSeek();
          }
          if (_dragMoved) {
            _updateFromGlobalPosition(
              event.position,
              context,
              live: _shouldLiveSeek(),
            );
          }
        },
        onPointerUp: (event) {
          final downPosition = _downPosition;
          final didDrag = _dragMoved;
          final isTap =
              downPosition != null &&
              !didDrag &&
              (event.position - downPosition).distance <= _tapSlop;
          _downPosition = null;
          _dragMoved = false;
          _lastLiveSeekAt = null;
          if (isTap && widget.onTap != null) {
            widget.onTap?.call();
          } else if (didDrag) {
            seekController.endSeek();
          }
          if (didDrag) {
            widget.onDragStateChanged?.call(false);
          }
          if (mounted) {
            setState(() {
              _dragging = false;
              _previewValue = null;
            });
          }
        },
        onPointerCancel: (_) {
          final didDrag = _dragMoved;
          _downPosition = null;
          _dragMoved = false;
          _lastLiveSeekAt = null;
          if (didDrag) {
            widget.onDragStateChanged?.call(false);
            seekController.cancelSeek();
          }
          if (mounted) {
            setState(() {
              _dragging = false;
              _previewValue = null;
            });
          }
        },
        child: child,
      ),
    );
  }

  bool _shouldLiveSeek() {
    final now = DateTime.now();
    final lastLiveSeekAt = _lastLiveSeekAt;
    if (lastLiveSeekAt != null &&
        now.difference(lastLiveSeekAt) < _liveSeekInterval) {
      return false;
    }
    _lastLiveSeekAt = now;
    return true;
  }

  void _updateFromGlobalPosition(
    Offset position,
    BuildContext context, {
    required bool live,
  }) {
    final box = context.findRenderObject() as RenderBox?;
    final width = box?.size.width ?? 0;
    if (box == null || width <= 0) {
      return;
    }
    final local = box.globalToLocal(position);
    final value = (local.dx / width).clamp(0.0, 1.0);
    final oldValue = _previewValue;
    if (oldValue != null && (oldValue - value).abs() < 0.001) {
      return;
    }
    setState(() {
      _dragging = true;
      _previewValue = value;
    });
    widget.seekController?.updateSeek(value, live: live);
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
  Duration? _queuedLiveSeekPosition;
  Future<void>? _liveSeekFuture;
  bool _liveSeekInFlight = false;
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
        widget.onError?.call(_activeUrl);
      }
    }
  }

  void _disposeControllers() {
    _chewieController?.dispose();
    _videoController?.removeListener(_handleVideoProgress);
    _videoController?.dispose();
    _chewieController = null;
    _videoController = null;
    _queuedLiveSeekPosition = null;
    _liveSeekFuture = null;
    _liveSeekInFlight = false;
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
      return _buildLoadingCover(alpha: 0.18);
    }
    if (_initializing) {
      return _buildLoadingCover(alpha: 0.34);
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
                widget.playUrl.isEmpty
                    ? context.t('videoUrlPending')
                    : context.t('videoInitFailed'),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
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

  Widget _buildLoadingCover({required double alpha}) {
    return Stack(
      fit: StackFit.expand,
      children: [
        NetworkImageView(url: widget.coverUrl, borderRadius: 0),
        Container(color: Colors.black.withValues(alpha: alpha)),
        const Center(child: CircularProgressIndicator(color: Colors.white)),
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

  void _updateExternalSeek(double value, {required bool live}) {
    final controller = _videoController;
    if (!_seeking || !_canSeek(controller)) {
      return;
    }
    final duration = controller!.value.duration;
    final targetMs = (duration.inMilliseconds * value).round().clamp(
      0,
      duration.inMilliseconds,
    );
    _seekPreviewPosition = Duration(milliseconds: targetMs);
    _emitSeekProgress(visible: true);
    if (live) {
      _seekLiveTo(_seekPreviewPosition);
    }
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
    _queuedLiveSeekPosition = null;
    _emitSeekProgressAt(target, dragging: false);
    try {
      await _liveSeekFuture;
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
    _queuedLiveSeekPosition = null;
    if (controller != null && _wasPlayingBeforeSeek && widget.playing) {
      controller.play();
    }
    _seeking = false;
    _emitSeekProgress(visible: true, dragging: false);
  }

  bool _canSeek(VideoPlayerController? controller) {
    if (controller == null || !controller.value.isInitialized) {
      return false;
    }
    final duration = controller.value.duration;
    return duration > Duration.zero;
  }

  void _emitSeekProgress({required bool visible, bool? dragging}) {
    final controller = _videoController;
    if (controller == null || !controller.value.isInitialized) {
      return;
    }
    final position = _seeking
        ? _seekPreviewPosition
        : controller.value.position;
    _emitSeekProgressAt(position, dragging: dragging ?? _seeking);
  }

  void _emitSeekProgressAt(Duration position, {required bool dragging}) {
    widget.onSeekProgressChanged?.call(
      PlayerSeekProgress(
        visible: true,
        position: position,
        duration: _videoController?.value.duration ?? Duration.zero,
        dragging: dragging,
      ),
    );
  }

  void _seekLiveTo(Duration target) {
    if (_liveSeekInFlight) {
      _queuedLiveSeekPosition = target;
      return;
    }
    _liveSeekFuture = _performLiveSeek(target);
    unawaited(_liveSeekFuture);
  }

  Future<void> _performLiveSeek(Duration target) async {
    final controller = _videoController;
    if (!_seeking || !_canSeek(controller)) {
      return;
    }
    _liveSeekInFlight = true;
    try {
      await controller!.seekTo(target);
    } catch (_) {
      // Keep drag feedback responsive even if the platform drops a seek.
    } finally {
      _liveSeekInFlight = false;
      final queuedTarget = _queuedLiveSeekPosition;
      _queuedLiveSeekPosition = null;
      if (queuedTarget != null && _seeking && _canSeek(_videoController)) {
        _seekLiveTo(queuedTarget);
      }
    }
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
