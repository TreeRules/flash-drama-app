import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_theme.dart';
import '../models/drama_model.dart';
import '../providers/drama_provider.dart';
import '../utils/data_converter.dart';
import '../utils/toast_util.dart';
import '../widgets/network_image_view.dart';

class VideoFeedPage extends StatefulWidget {
  const VideoFeedPage({super.key, this.active = true});

  final bool active;

  @override
  State<VideoFeedPage> createState() => _VideoFeedPageState();
}

class _VideoFeedPageState extends State<VideoFeedPage> {
  int _index = 0;
  bool _playing = true;
  bool _liked = false;
  bool _muted = false;
  double _speed = 1;
  int _progress = 45;
  Timer? _timer;

  static const _fallback = [
    DramaModel(
      id: 1,
      title: '总裁的伪装恋人',
      summary: '她奉命潜入集团，却被一纸合约卷进高能反转。',
      coverUrl:
          'https://images.unsplash.com/photo-1544005313-94ddf0286df2?q=80&w=900&auto=format&fit=crop',
      playCount: 235000,
      heatScore: 45000,
      publishedEpisodeCount: 24,
    ),
    DramaModel(
      id: 2,
      title: '复仇女王归来',
      summary: '重生归来，她要拿回属于自己的一切。',
      coverUrl:
          'https://images.unsplash.com/photo-1533928214318-f2f65a19363d?q=80&w=900&auto=format&fit=crop',
      playCount: 310000,
      heatScore: 92000,
      publishedEpisodeCount: 32,
    ),
    DramaModel(
      id: 3,
      title: '演员高小安前传',
      summary: '都市名利场里，一个隐藏身份的演员突然爆红。',
      coverUrl:
          'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?q=80&w=900&auto=format&fit=crop',
      playCount: 189000,
      heatScore: 38000,
      publishedEpisodeCount: 18,
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<DramaProvider>();
      if (provider.homeData.hotList.isEmpty && provider.dramas.isEmpty) {
        provider.loadInitial();
      }
    });
    _timer = Timer.periodic(const Duration(milliseconds: 1500), (_) {
      if (!widget.active || !_playing || !mounted) {
        return;
      }
      setState(() {
        _progress += 5;
        if (_progress >= 100) {
          _progress = 0;
          ToastUtil.show('观看满 30 秒，贡献值 +10');
        }
      });
    });
  }

  @override
  void didUpdateWidget(covariant VideoFeedPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active && !widget.active) {
      setState(() => _playing = false);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  List<DramaModel> _feedItems(DramaProvider provider) {
    final list = [
      ...provider.homeData.hotList,
      ...provider.homeData.recommendList,
      ...provider.dramas,
    ];
    final deduped = <int, DramaModel>{};
    for (final item in list) {
      deduped[item.id] = item;
    }
    return deduped.values.isEmpty ? _fallback : deduped.values.toList();
  }

  void _move(int delta, int count) {
    if (count == 0) {
      return;
    }
    final next = (_index + delta).clamp(0, count - 1).toInt();
    if (next == _index) {
      ToastUtil.show(delta > 0 ? '已经是今日最后一条推荐' : '已经是第一条推荐');
      return;
    }
    setState(() {
      _index = next;
      _liked = false;
      _progress = 0;
      _playing = true;
    });
    ToastUtil.show(delta > 0 ? '已切换下一集' : '已返回上一集');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Consumer<DramaProvider>(
        builder: (context, provider, _) {
          final items = _feedItems(provider);
          final safeIndex = _index.clamp(0, items.length - 1).toInt();
          final drama = items[safeIndex];
          return GestureDetector(
            onTap: () => setState(() => _playing = !_playing),
            onVerticalDragEnd: (details) {
              final velocity = details.primaryVelocity ?? 0;
              if (velocity < -120) {
                _move(1, items.length);
              } else if (velocity > 120) {
                _move(-1, items.length);
              }
            },
            child: Container(
              color: Colors.black,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: NetworkImageView(
                      url: drama.horizontalCoverUrl.isNotEmpty
                          ? drama.horizontalCoverUrl
                          : drama.coverUrl,
                      borderRadius: 0,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned.fill(
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black54,
                            Colors.transparent,
                            Colors.black87,
                          ],
                        ),
                      ),
                    ),
                  ),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 12, 18, 88),
                      child: Column(
                        children: [
                          _VideoHeader(
                            speed: _speed,
                            muted: _muted,
                            onSpeed: (value) => setState(() => _speed = value),
                            onMuted: () {
                              setState(() => _muted = !_muted);
                              ToastUtil.show(_muted ? '静音已取消' : '静音已开启');
                            },
                          ),
                          const Spacer(),
                          if (!_playing)
                            Container(
                              width: 70,
                              height: 70,
                              decoration: BoxDecoration(
                                color: AppTheme.brandRed.withValues(
                                  alpha: 0.86,
                                ),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.brandRed.withValues(
                                      alpha: 0.42,
                                    ),
                                    blurRadius: 22,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.play_arrow_rounded,
                                color: Colors.white,
                                size: 42,
                              ),
                            ),
                          const Spacer(),
                          Transform.translate(
                            offset: const Offset(0, 42),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: _VideoText(
                                    drama: drama,
                                    speed: _speed,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                _ActionRail(
                                  liked: _liked,
                                  progress: _progress,
                                  drama: drama,
                                  onLike: () {
                                    setState(() => _liked = !_liked);
                                    ToastUtil.show(
                                      _liked ? '取消点赞' : '收到点赞，贡献值 +1',
                                    );
                                  },
                                  onComment: () => _showComments(context),
                                  onShare: () => ToastUtil.show('分享海报已生成'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 76,
                    child: _EpisodeEntrance(
                      total: 45,
                      onTap: () => _showEpisodes(context, drama),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showComments(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.cardBg,
      barrierColor: Colors.black54,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _CommentsSheet(),
    );
  }

  void _showEpisodes(BuildContext context, DramaModel drama) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      barrierColor: Colors.black54,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _EpisodeSheet(drama: drama, total: 45),
    );
  }
}

class _VideoHeader extends StatelessWidget {
  const _VideoHeader({
    required this.speed,
    required this.muted,
    required this.onSpeed,
    required this.onMuted,
  });

  final double speed;
  final bool muted;
  final ValueChanged<double> onSpeed;
  final VoidCallback onMuted;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Spacer(),
        PopupMenuButton<double>(
          tooltip: '倍速',
          color: AppTheme.cardBg,
          onSelected: onSpeed,
          itemBuilder: (context) => [1.0, 1.5, 2.0]
              .map(
                (item) => PopupMenuItem<double>(
                  value: item,
                  child: Text(
                    '${item}x',
                    style: TextStyle(
                      color: speed == item
                          ? AppTheme.brandGold
                          : AppTheme.textSecondary,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              )
              .toList(),
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white12),
            ),
            child: const Icon(
              Icons.speed_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
        const SizedBox(width: 10),
        IconButton.filled(
          style: IconButton.styleFrom(
            backgroundColor: Colors.white.withValues(alpha: 0.12),
          ),
          onPressed: onMuted,
          icon: Icon(muted ? Icons.volume_off : Icons.volume_up, size: 18),
        ),
      ],
    );
  }
}

class _EpisodeEntrance extends StatelessWidget {
  const _EpisodeEntrance({required this.total, required this.onTap});

  final int total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.34),
          border: Border(
            top: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
            bottom: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x66000000),
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.playlist_play, color: AppTheme.brandGold),
            const SizedBox(width: 8),
            const Text(
              '全集播放',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$total集',
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
            const Spacer(),
            const Icon(Icons.keyboard_arrow_up, color: Colors.white, size: 20),
          ],
        ),
      ),
    );
  }
}

class _EpisodeSheet extends StatefulWidget {
  const _EpisodeSheet({required this.drama, required this.total});

  final DramaModel drama;
  final int total;

  @override
  State<_EpisodeSheet> createState() => _EpisodeSheetState();
}

class _EpisodeSheetState extends State<_EpisodeSheet> {
  int _selectedRange = 0;
  int _selectedEpisode = 1;

  List<(int, int)> get _ranges {
    final ranges = <(int, int)>[];
    for (var start = 1; start <= widget.total; start += 30) {
      final end = (start + 29).clamp(1, widget.total);
      ranges.add((start, end));
    }
    return ranges;
  }

  @override
  Widget build(BuildContext context) {
    final ranges = _ranges;
    final range = ranges[_selectedRange];
    final episodes = List<int>.generate(
      range.$2 - range.$1 + 1,
      (index) => range.$1 + index,
    );
    return SafeArea(
      top: false,
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.62,
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          width: 54,
                          height: 72,
                          child: NetworkImageView(
                            url: widget.drama.coverUrl,
                            borderRadius: 0,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    widget.drama.displayTitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Color(0xFF111827),
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                const Icon(
                                  Icons.chevron_right,
                                  color: Color(0xFF111827),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '已完结 共${widget.total}集',
                              style: const TextStyle(
                                color: Color(0xFF8B8B8B),
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    '选集',
                    style: TextStyle(
                      color: Color(0xFF111827),
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      for (var i = 0; i < ranges.length; i++) ...[
                        GestureDetector(
                          onTap: () => setState(() => _selectedRange = i),
                          child: Text(
                            '${ranges[i].$1}-${ranges[i].$2}',
                            style: TextStyle(
                              color: i == _selectedRange
                                  ? const Color(0xFF111827)
                                  : const Color(0xFF9CA3AF),
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        if (i != ranges.length - 1) const SizedBox(width: 28),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: episodes.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 6,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          mainAxisExtent: 56,
                        ),
                    itemBuilder: (context, index) {
                      final episode = episodes[index];
                      final selected = episode == _selectedEpisode;
                      return GestureDetector(
                        onTap: () {
                          setState(() => _selectedEpisode = episode);
                          ToastUtil.show('播放第 $episode 集');
                        },
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: selected
                                ? const Color(0xFFFFF2DF)
                                : const Color(0xFFF4F4F5),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Text(
                            '$episode',
                            style: TextStyle(
                              color: selected
                                  ? const Color(0xFFFF8A00)
                                  : const Color(0xFF27272A),
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VideoText extends StatelessWidget {
  const _VideoText({required this.drama, required this.speed});

  final DramaModel drama;
  final double speed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                drama.displayTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: AppTheme.brandGold.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(5),
              ),
              child: const Text(
                'Watch to Earn',
                style: TextStyle(
                  color: AppTheme.brandGold,
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          drama.summary.isNotEmpty ? drama.summary : '上下滑动切换短剧，点击暂停或继续播放。',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: AppTheme.textSecondary, height: 1.35),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.44),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white10),
          ),
          child: const Text(
            '[EN] What will happen if this contract gets exposed?',
            style: TextStyle(
              color: AppTheme.brandGold,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _ActionRail extends StatelessWidget {
  const _ActionRail({
    required this.liked,
    required this.progress,
    required this.drama,
    required this.onLike,
    required this.onComment,
    required this.onShare,
  });

  final bool liked;
  final int progress;
  final DramaModel drama;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 52,
          height: 52,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: progress / 100,
                color: AppTheme.brandGold,
                backgroundColor: AppTheme.border,
                strokeWidth: 3,
              ),
              const Icon(
                Icons.workspace_premium,
                color: AppTheme.brandGold,
                size: 20,
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          '+10',
          style: TextStyle(
            color: AppTheme.brandGold,
            fontSize: 10,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 22),
        _RailButton(
          icon: liked ? Icons.favorite : Icons.favorite_border,
          label: DataConverter.countText(
            drama.heatScore > 0 ? drama.heatScore : 45000,
          ),
          active: liked,
          onTap: onLike,
        ),
        _RailButton(
          icon: Icons.mode_comment_outlined,
          label: '评论',
          onTap: onComment,
        ),
        _RailButton(icon: Icons.share_outlined, label: '分享', onTap: onShare),
      ],
    );
  }
}

class _RailButton extends StatelessWidget {
  const _RailButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: active
                    ? AppTheme.brandRed
                    : Colors.black.withValues(alpha: 0.62),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white12),
              ),
              child: Icon(icon, color: Colors.white),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommentsSheet extends StatelessWidget {
  const _CommentsSheet();

  @override
  Widget build(BuildContext context) {
    final comments = const [
      ('苏晴全球后援会', '这个反转太绝了，已经开始等下一集。'),
      ('RWA-Holder-392', '边看边拿贡献值，这个玩法很上头。'),
      ('FlashDrama用户', '求更新，今晚必须追完。'),
    ];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Text(
                  '社区热评',
                  style: TextStyle(
                    color: AppTheme.brandGold,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.keyboard_arrow_down,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
            ...comments.map(
              (item) => Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.28),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '@${item.$1}',
                      style: const TextStyle(
                        color: AppTheme.brandGold,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      item.$2,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Expanded(
                  child: TextField(
                    decoration: InputDecoration(hintText: '参与讨论，赢贡献值奖励'),
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton(
                  onPressed: () {
                    Navigator.pop(context);
                    ToastUtil.show('发送成功，贡献值 +2');
                  },
                  child: const Text('发表'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
