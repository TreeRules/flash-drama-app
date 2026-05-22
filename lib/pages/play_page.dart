import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/constants/app_theme.dart';
import '../providers/player_provider.dart';
import '../widgets/app_top_bar.dart';
import '../widgets/empty_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/player_layout.dart';

class PlayPageArgs {
  const PlayPageArgs({required this.dramaId, this.episodeId});

  final int dramaId;
  final int? episodeId;
}

class PlayPage extends StatefulWidget {
  const PlayPage({super.key, required this.args});

  final PlayPageArgs args;

  @override
  State<PlayPage> createState() => _PlayPageState();
}

class _PlayPageState extends State<PlayPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (widget.args.dramaId <= 0) {
        return;
      }
      final playerProvider = context.read<PlayerProvider>();
      await playerProvider.loadDrama(
        dramaId: widget.args.dramaId,
        episodeId: widget.args.episodeId,
      );
      await playerProvider.recordHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Consumer<PlayerProvider>(
          builder: (context, provider, _) {
            if (provider.loading && provider.drama == null) {
              return const Scaffold(
                appBar: AppTopBar(title: '播放'),
                body: LoadingView(message: '正在读取播放信息'),
              );
            }
            final drama = provider.drama;
            if (drama == null) {
              return Scaffold(
                appBar: const AppTopBar(title: '播放'),
                body: EmptyView(
                  title: '未找到短剧',
                  subtitle: '请检查跳转参数 dramaId 或详情接口返回数据',
                  onRetry: () => context.read<PlayerProvider>().loadDrama(
                    dramaId: widget.args.dramaId,
                    episodeId: widget.args.episodeId,
                  ),
                ),
              );
            }
            final current = provider.currentEpisode;
            final total = provider.episodes.isNotEmpty
                ? provider.episodes.length
                : drama.displayEpisodeCount;
            final currentIndex = provider.episodes.indexWhere(
              (item) => item.id == current?.id,
            );
            final currentNo = current?.episodeNo == 0
                ? (currentIndex < 0 ? 1 : currentIndex + 1)
                : current?.episodeNo ?? 1;
            return Stack(
              children: [
                Positioned.fill(
                  child: Center(
                    child: PlayerLayout(
                      playUrl: provider.currentPlayUrl,
                      coverUrl: current?.coverUrl.isNotEmpty == true
                          ? current!.coverUrl
                          : drama.coverUrl,
                      title: current?.displayTitle ?? drama.displayTitle,
                      aspectRatio: 9 / 16,
                    ),
                  ),
                ),
                Positioned(
                  left: 12,
                  right: 12,
                  top: MediaQuery.of(context).padding.top + 6,
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => AppRoutes.back(context),
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                      ),
                      Expanded(
                        child: Text(
                          '第$currentNo集',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: MediaQuery.of(context).padding.bottom + 16,
                  child: _EpisodeSelectorBar(
                    title: drama.displayTitle,
                    currentNo: currentNo,
                    total: total,
                    onTap: () => _showEpisodeSheet(context, provider),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _showEpisodeSheet(BuildContext context, PlayerProvider provider) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.cardBg,
      barrierColor: Colors.black54,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        final drama = provider.drama;
        final episodes = provider.episodes;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        drama?.displayTitle ?? '选集',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    Text(
                      '全${episodes.length}集',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (episodes.isEmpty)
                  const EmptyView(title: '暂无剧集', subtitle: '后端返回 episodes 后会显示选集')
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: episodes.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 6,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                        ),
                    itemBuilder: (context, index) {
                      final episode = episodes[index];
                      final selected = provider.currentEpisode?.id == episode.id;
                      final episodeNo = episode.episodeNo == 0
                          ? index + 1
                          : episode.episodeNo;
                      return _EpisodeButton(
                        text: '$episodeNo',
                        selected: selected,
                        onTap: () async {
                          Navigator.pop(sheetContext);
                          await provider.selectEpisode(episode);
                          await provider.recordHistory();
                        },
                      );
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _EpisodeSelectorBar extends StatelessWidget {
  const _EpisodeSelectorBar({
    required this.title,
    required this.currentNo,
    required this.total,
    required this.onTap,
  });

  final String title;
  final int currentNo;
  final int total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.78),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white24),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                '$title  第$currentNo集 / 全$total集',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const Icon(Icons.keyboard_arrow_up, color: Colors.white),
          ],
        ),
      ),
    );
  }
}

class _EpisodeButton extends StatelessWidget {
  const _EpisodeButton({
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppTheme.brandRed : const Color(0xFFEEEFF3),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: selected ? Colors.white : AppTheme.darkBg,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}
