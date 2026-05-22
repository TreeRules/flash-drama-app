import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/constants/app_theme.dart';
import '../models/drama_model.dart';
import '../models/history_record.dart';
import '../providers/favorite_provider.dart';
import '../providers/history_provider.dart';
import '../providers/user_provider.dart';
import '../utils/toast_util.dart';
import '../widgets/app_top_bar.dart';
import '../widgets/drama_card.dart';
import '../widgets/empty_view.dart';
import '../widgets/network_image_view.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FavoriteProvider>().loadFavorites();
      context.read<HistoryProvider>().loadHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            final userProvider = context.read<UserProvider>();
            final favoriteProvider = context.read<FavoriteProvider>();
            final historyProvider = context.read<HistoryProvider>();
            await userProvider.refreshProfile(showError: false);
            await favoriteProvider.loadFavorites();
            await historyProvider.loadHistory();
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 104),
            children: const [
              _ProfileTopActions(),
              SizedBox(height: 8),
              _ProfileSummaryCard(),
              SizedBox(height: 18),
              _WatchHistorySection(),
              SizedBox(height: 18),
              _WelfareFeatureSection(),
              SizedBox(height: 22),
              _SettingsList(),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileTopActions extends StatelessWidget {
  const _ProfileTopActions();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        _TopMiniButton(
          icon: Icons.workspace_premium,
          tooltip: '会员中心',
          onTap: () => ToastUtil.show('打开会员中心'),
        ),
        const SizedBox(width: 8),
        _TopMiniButton(
          icon: Icons.settings,
          tooltip: '设置',
          onTap: () => ToastUtil.show('打开设置'),
        ),
      ],
    );
  }
}

class _ProfileSummaryCard extends StatelessWidget {
  const _ProfileSummaryCard();

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
        boxShadow: [
          BoxShadow(
            color: AppTheme.brandRed.withValues(alpha: 0.14),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 56,
                  height: 56,
                  child: CircleAvatar(
                    backgroundColor: AppTheme.darkBg,
                    backgroundImage: user?.avatarUrl.isNotEmpty == true
                        ? NetworkImage(user!.avatarUrl)
                        : null,
                    child: user?.avatarUrl.isNotEmpty == true
                        ? null
                        : const Icon(
                            Icons.person,
                            color: AppTheme.textSecondary,
                            size: 30,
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
                              user?.displayName ?? '闪燃用户',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.brandGold.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'VIP',
                              style: TextStyle(
                                color: AppTheme.brandGold,
                                fontSize: 9,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '账号：${user?.mobileMasked.isNotEmpty == true ? user!.mobileMasked : '138****9527'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'V1',
                  style: TextStyle(
                    color: AppTheme.brandGold,
                    fontSize: 42,
                    height: 0.95,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
              ),
              child: const Row(
                children: [
                  Expanded(
                    child: _MemberStatus(title: '会员等级', subtitle: '白金会员'),
                  ),
                  _ProfileDivider(),
                  Expanded(
                    child: _MemberStatus(title: 'VIP短剧', subtitle: '127/208 部'),
                  ),
                  _ProfileDivider(),
                  Expanded(
                    child: _MemberStatus(title: '闪燃币', subtitle: '1250 枚'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            height: 34,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            alignment: Alignment.centerLeft,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.18),
              border: Border(
                top: BorderSide(color: Colors.white.withValues(alpha: 0.06)),
                bottom: BorderSide(color: Colors.white.withValues(alpha: 0.06)),
              ),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.workspace_premium,
                  color: AppTheme.brandGold,
                  size: 15,
                ),
                SizedBox(width: 6),
                Text(
                  '有效期至 2026-12-31 · 已解锁 127/208 部 VIP 短剧',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const _ProfileActionSection(),
        ],
      ),
    );
  }
}

class _MemberStatus extends StatelessWidget {
  const _MemberStatus({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _TopMiniButton extends StatelessWidget {
  const _TopMiniButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.22),
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: Colors.white12),
          ),
          child: Icon(icon, color: AppTheme.brandGold, size: 16),
        ),
      ),
    );
  }
}

class _ProfileDivider extends StatelessWidget {
  const _ProfileDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 34,
      margin: const EdgeInsets.symmetric(horizontal: 12),
      color: Colors.white12,
    );
  }
}

class _ProfileActionSection extends StatelessWidget {
  const _ProfileActionSection();

  @override
  Widget build(BuildContext context) {
    final items = [
      _ActionItem(
        Icons.favorite,
        '我的点赞',
        AppTheme.brandRed,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const InteractionListPage(initialIndex: 0),
          ),
        ),
      ),
      _ActionItem(
        Icons.star,
        '我的收藏',
        AppTheme.brandGold,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const InteractionListPage(initialIndex: 1),
          ),
        ),
      ),
      _ActionItem(Icons.local_fire_department, '我的燃值', Colors.orangeAccent),
      _ActionItem(Icons.group_add, '邀请好友', AppTheme.success),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 14),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            Expanded(child: _CompactActionCard(item: items[i])),
            if (i != items.length - 1) const SizedBox(width: 4),
          ],
        ],
      ),
    );
  }
}

class _ActionItem {
  const _ActionItem(this.icon, this.title, this.color, {this.onTap});

  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback? onTap;
}

class _CompactActionCard extends StatelessWidget {
  const _CompactActionCard({required this.item});

  final _ActionItem item;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: item.onTap ?? () => ToastUtil.show('打开：${item.title}'),
      child: SizedBox(
        height: 58,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(item.icon, color: item.color, size: 23),
            const SizedBox(height: 6),
            Text(
              item.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WatchHistorySection extends StatelessWidget {
  const _WatchHistorySection();

  @override
  Widget build(BuildContext context) {
    return Consumer<HistoryProvider>(
      builder: (context, provider, _) {
        final records = provider.records
            .where((record) => record.drama != null)
            .take(6)
            .toList();
        return _Section(
          title: '观看历史',
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.cardBg.withValues(alpha: 0.76),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.border),
            ),
            child: records.isEmpty
                ? const SizedBox(height: 116, child: _FakeHistoryList())
                : SizedBox(
                    height: 116,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: records.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (context, index) =>
                          _HistoryMiniCard(record: records[index]),
                    ),
                  ),
          ),
        );
      },
    );
  }
}

class _FakeHistoryList extends StatelessWidget {
  const _FakeHistoryList();

  static const _items = [
    (
      '总裁的伪装恋人',
      '第12集',
      'https://images.unsplash.com/photo-1544005313-94ddf0286df2?q=80&w=500&auto=format&fit=crop',
    ),
    (
      '复仇女王归来',
      '第8集',
      'https://images.unsplash.com/photo-1533928214318-f2f65a19363d?q=80&w=500&auto=format&fit=crop',
    ),
    (
      '演员高小安前传',
      '第5集',
      'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?q=80&w=500&auto=format&fit=crop',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: _items.length,
      separatorBuilder: (_, _) => const SizedBox(width: 10),
      itemBuilder: (context, index) {
        final item = _items[index];
        return GestureDetector(
          onTap: () => ToastUtil.show('继续观看：${item.$1}'),
          child: SizedBox(
            width: 112,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: NetworkImageView(
                            url: item.$3,
                            borderRadius: 0,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          right: 6,
                          bottom: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.66),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              item.$2,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  item.$1,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _HistoryMiniCard extends StatelessWidget {
  const _HistoryMiniCard({required this.record});

  final HistoryRecord record;

  @override
  Widget build(BuildContext context) {
    final drama = record.drama!;
    final episode = record.episode;
    return GestureDetector(
      onTap: () =>
          AppRoutes.toPlay(context, dramaId: drama.id, episodeId: episode?.id),
      child: SizedBox(
        width: 112,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: NetworkImageView(
                        url: drama.coverUrl,
                        borderRadius: 0,
                      ),
                    ),
                    Positioned(
                      right: 6,
                      bottom: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.66),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          episode?.displayTitle.isNotEmpty == true
                              ? episode!.displayTitle
                              : '${drama.displayEpisodeCount}集',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              drama.displayTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WelfareFeatureSection extends StatelessWidget {
  const _WelfareFeatureSection();

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.account_balance_wallet_outlined, '钱包', AppTheme.brandGold),
      (Icons.how_to_vote_outlined, 'DAO', Colors.cyanAccent),
      (Icons.groups_2_outlined, '团长', AppTheme.success),
    ];
    return _Section(
      title: '会员工具',
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: AppTheme.cardBg.withValues(alpha: 0.76),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppTheme.border),
        ),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++) ...[
              Expanded(
                child: _SegmentFeatureCard(
                  icon: items[i].$1,
                  title: items[i].$2,
                  color: items[i].$3,
                ),
              ),
              if (i != items.length - 1)
                Container(
                  width: 1,
                  height: 46,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SegmentFeatureCard extends StatelessWidget {
  const _SegmentFeatureCard({
    required this.icon,
    required this.title,
    required this.color,
  });

  final IconData icon;
  final String title;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => ToastUtil.show('打开：$title'),
      child: SizedBox(
        height: 72,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 7),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsList extends StatelessWidget {
  const _SettingsList();

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.privacy_tip_outlined, '隐私设置'),
      (Icons.notifications_none, '通知与推送'),
      (Icons.tune, '播放与流量'),
      (Icons.cleaning_services_outlined, '清除缓存 (2.3GB)'),
    ];
    return Column(
      children: [
        ...items.map(
          (item) => ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
            leading: Icon(item.$1, color: AppTheme.textSecondary),
            title: Text(
              item.$2,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            trailing: const Icon(
              Icons.chevron_right,
              color: AppTheme.textSecondary,
            ),
            onTap: () => ToastUtil.show('打开：${item.$2}'),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => context.read<UserProvider>().logout(),
            icon: const Icon(Icons.logout, color: AppTheme.brandRed),
            label: const Text('退出当前登录'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: BorderSide(
                color: AppTheme.brandRed.withValues(alpha: 0.45),
              ),
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
          ),
        ),
      ],
    );
  }
}

class InteractionListPage extends StatelessWidget {
  const InteractionListPage({super.key, required this.initialIndex});

  final int initialIndex;

  static const _likedDramas = [
    DramaModel(
      id: 9101,
      title: '总裁的伪装恋人',
      summary: '契约婚姻里的高能反转。',
      coverUrl:
          'https://images.unsplash.com/photo-1544005313-94ddf0286df2?q=80&w=900&auto=format&fit=crop',
      categoryId: 1,
      score: 9.8,
      playCount: 2350000,
      publishedEpisodeCount: 32,
      recommendFlag: 1,
    ),
    DramaModel(
      id: 9102,
      title: '演员高小安前传',
      summary: '都市名利场里，一个隐藏身份的演员突然爆红。',
      coverUrl:
          'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?q=80&w=900&auto=format&fit=crop',
      categoryId: 5,
      score: 9.6,
      playCount: 1860000,
      publishedEpisodeCount: 28,
    ),
  ];

  static const _favoriteFallback = [
    DramaModel(
      id: 9201,
      title: '复仇女王归来',
      summary: '她要拿回属于自己的一切。',
      coverUrl:
          'https://images.unsplash.com/photo-1533928214318-f2f65a19363d?q=80&w=900&auto=format&fit=crop',
      categoryId: 4,
      score: 9.7,
      playCount: 3120000,
      publishedEpisodeCount: 40,
    ),
    DramaModel(
      id: 9202,
      title: '错嫁后我爆红了',
      summary: '豪门错爱与逆袭人生。',
      coverUrl:
          'https://images.unsplash.com/photo-1517841905240-472988babdf9?q=80&w=900&auto=format&fit=crop',
      categoryId: 1,
      score: 9.5,
      playCount: 980000,
      publishedEpisodeCount: 24,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: initialIndex,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 10, 4, 8),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: '返回',
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 18,
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: SizedBox(
                          width: 188,
                          height: 52,
                          child: Theme(
                            data: ThemeData(
                              splashColor: Colors.transparent,
                              highlightColor: Colors.transparent,
                              hoverColor: Colors.transparent,
                            ),
                            child: TabBar(
                              isScrollable: false,
                              labelPadding: EdgeInsets.zero,
                              dividerColor: Colors.transparent,
                              indicatorColor: Colors.transparent,
                              overlayColor: WidgetStatePropertyAll<Color>(
                                Colors.transparent,
                              ),
                              labelColor: AppTheme.brandGold,
                              unselectedLabelColor: Colors.white,
                              labelStyle: TextStyle(
                                fontSize: 17,
                                height: 1.2,
                                fontWeight: FontWeight.w900,
                              ),
                              unselectedLabelStyle: TextStyle(
                                fontSize: 17,
                                height: 1.2,
                                fontWeight: FontWeight.w900,
                              ),
                              tabs: [
                                Tab(text: '我的点赞'),
                                Tab(text: '我的收藏'),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    const _InteractionGrid(dramas: _likedDramas),
                    Consumer<FavoriteProvider>(
                      builder: (context, provider, _) {
                        final dramas = provider.favorites.isEmpty
                            ? _favoriteFallback
                            : provider.favorites;
                        return _InteractionGrid(dramas: dramas);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InteractionGrid extends StatelessWidget {
  const _InteractionGrid({required this.dramas});

  final List<DramaModel> dramas;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 104),
      itemCount: dramas.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 18,
        mainAxisSpacing: 14,
        mainAxisExtent: 294,
      ),
      itemBuilder: (context, index) => DramaCard(drama: dramas[index]),
    );
  }
}

class FavoriteListPage extends StatefulWidget {
  const FavoriteListPage({super.key});

  @override
  State<FavoriteListPage> createState() => _FavoriteListPageState();
}

class _FavoriteListPageState extends State<FavoriteListPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FavoriteProvider>().loadFavorites();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar(title: '我的收藏'),
      body: SafeArea(
        top: false,
        child: Consumer<FavoriteProvider>(
          builder: (context, provider, _) {
            if (provider.favorites.isEmpty) {
              return const EmptyView(
                title: '暂无收藏',
                subtitle: '在详情页点击收藏后会同步到这里',
              );
            }
            return GridView.builder(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 104),
              itemCount: provider.favorites.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 18,
                mainAxisSpacing: 14,
                mainAxisExtent: 294,
              ),
              itemBuilder: (context, index) =>
                  DramaCard(drama: provider.favorites[index]),
            );
          },
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 10),
        child,
      ],
    );
  }
}
