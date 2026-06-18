import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/constants/app_theme.dart';
import '../l10n/app_text.dart';
import '../models/drama_model.dart';
import '../models/episode_model.dart';
import '../models/history_record.dart';
import '../models/user_model.dart';
import '../providers/favorite_provider.dart';
import '../providers/history_provider.dart';
import '../providers/language_provider.dart';
import '../providers/like_provider.dart';
import '../providers/user_provider.dart';
import '../utils/avatar_image_provider.dart';
import '../utils/toast_util.dart';
import '../widgets/app_top_bar.dart';
import '../widgets/drama_card.dart';
import '../widgets/empty_view.dart';
import '../widgets/network_image_view.dart';

void _showComingSoon() {
  ToastUtil.show(AppText.cached('comingSoon'));
}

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
      backgroundColor: Colors.transparent,
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppTheme.pageGradient),
        child: SafeArea(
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
                SizedBox(height: 22),
                _SettingsList(),
              ],
            ),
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
    final language = context.watch<LanguageProvider>().current;
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        _TopMiniButton(
          icon: Icons.language,
          tooltip: AppText.of(language, 'language'),
          onTap: () => AppRoutes.push(context, AppRoutes.language),
        ),
        const SizedBox(width: 8),
        _TopMiniButton(
          icon: Icons.settings,
          tooltip: AppText.of(language, 'settings'),
          onTap: _showComingSoon,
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
    return _ActiveMemberCard(
      user: user ?? UserModel(nickname: context.t('flashUser'), mobileMasked: 'admin'),
    );
  }
}

class _ActiveMemberCard extends StatelessWidget {
  const _ActiveMemberCard({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 2, 8, 14),
          child: _ProfileIdentityRow(user: user),
        ),
        const _ProfileActionSection(),
      ],
    );
  }
}

class _ProfileIdentityRow extends StatelessWidget {
  const _ProfileIdentityRow({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final signature = user.signature.trim().isEmpty
        ? context.t('noSignature')
        : user.signature.trim();
    final avatarProvider = avatarImageProvider(user.avatarUrl, cacheSize: 192);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 54,
              height: 54,
              child: CircleAvatar(
                backgroundColor: const Color(0xFF321015),
                foregroundImage: avatarProvider,
                child: const Icon(
                  Icons.person,
                  color: AppTheme.textSecondary,
                  size: 29,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context
                        .t('accountPrefix')
                        .replaceFirst('{account}', _accountText(context, user)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11,
                      height: 1.15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            _EditProfileButton(
              onTap: () => AppRoutes.push(context, AppRoutes.profileEdit),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          signature,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
            height: 1.15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

String _accountText(BuildContext context, UserModel? user) {
  if (user == null) {
    return context.t('notLoggedIn');
  }
  if (user.username.isNotEmpty) {
    return user.username;
  }
  if (user.email.isNotEmpty) {
    return user.email;
  }
  if (user.emailMasked.isNotEmpty) {
    return user.emailMasked;
  }
  return user.mobileMasked.isNotEmpty ? user.mobileMasked : context.t('notBound');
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

class _EditProfileButton extends StatelessWidget {
  const _EditProfileButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: const BorderSide(color: AppTheme.brandRed, width: 1.4),
        minimumSize: const Size(74, 30),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
      child: Text(
        context.t('editProfile'),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900),
      ),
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
        context.t('myLikes'),
        AppTheme.brandRed,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const InteractionListPage(initialIndex: 0),
          ),
        ),
      ),
      _ActionItem(
        Icons.star,
        context.t('myFavorites'),
        AppTheme.brandGold,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const InteractionListPage(initialIndex: 1),
          ),
        ),
      ),
      _ActionItem(Icons.group_add, context.t('inviteFriends'), AppTheme.success),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 6, 0, 0),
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
      onTap: item.onTap ?? _showComingSoon,
      child: SizedBox(
        height: 56,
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
            .take(3)
            .toList();
        return _Section(
          title: context.t('watchHistory'),
          action: records.isEmpty
              ? null
              : TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const WatchHistoryListPage(),
                    ),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.brandGold,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    context.t('viewAll'),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF2A090D).withValues(alpha: 0.92),
                  const Color(0xFF26080B).withValues(alpha: 0.90),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
            ),
            child: records.isEmpty
                ? const SizedBox(height: 116, child: _CompactHistoryEmptyView())
                : LayoutBuilder(
                    builder: (context, constraints) {
                      const spacing = 10.0;
                      final cardWidth =
                          (constraints.maxWidth - spacing * 2) / 3;
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (var index = 0; index < records.length; index++)
                            ...[
                              if (index > 0) const SizedBox(width: spacing),
                              _HistoryMiniCard(
                                record: records[index],
                                showMeta: false,
                                width: cardWidth,
                              ),
                            ],
                        ],
                      );
                    },
                  ),
          ),
        );
      },
    );
  }
}

class _CompactHistoryEmptyView extends StatelessWidget {
  const _CompactHistoryEmptyView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.movie_filter_outlined,
            size: 28,
            color: AppTheme.textSecondary,
          ),
          const SizedBox(height: 8),
          Text(
            context.t('noData'),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryMiniCard extends StatelessWidget {
  const _HistoryMiniCard({
    required this.record,
    this.showMeta = true,
    this.width,
  });

  final HistoryRecord record;
  final bool showMeta;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final drama = record.drama!;
    final episode = record.episode;
    final episodeNo = _episodeNo(episode);
    final total = drama.displayEpisodeCount;
    return GestureDetector(
      onTap: () =>
          AppRoutes.toPlay(context, dramaId: drama.id, episodeId: episode?.id),
      child: SizedBox(
        width: width ?? (showMeta ? double.infinity : 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: AspectRatio(
                aspectRatio: 3 / 4,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: NetworkImageView(
                    url: drama.coverUrl,
                    borderRadius: 0,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            if (showMeta) ...[
              const SizedBox(height: 6),
              Text(
                drama.displayTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                context
                    .t('episodeProgress')
                    .replaceFirst('{episode}', '$episodeNo')
                    .replaceFirst('{total}', '$total'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 11,
                  height: 1.15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  int _episodeNo(EpisodeModel? episode) {
    if (episode == null || episode.episodeNo <= 0) {
      return 1;
    }
    return episode.episodeNo;
  }
}

class WatchHistoryListPage extends StatefulWidget {
  const WatchHistoryListPage({super.key});

  @override
  State<WatchHistoryListPage> createState() => _WatchHistoryListPageState();
}

class _WatchHistoryListPageState extends State<WatchHistoryListPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HistoryProvider>().loadHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      appBar: AppTopBar(title: context.t('watchHistory')),
      body: SafeArea(
        top: false,
        child: Consumer<HistoryProvider>(
          builder: (context, provider, _) {
            final records = provider.records
                .where((record) => record.drama != null)
                .toList();
            if (records.isEmpty) {
              return EmptyView(
                title: context.t('noWatchHistory'),
                subtitle: context.t('watchHistoryEmptySubtitle'),
              );
            }
            return LayoutBuilder(
              builder: (context, constraints) {
                const horizontalPadding = 14.0;
                const crossAxisSpacing = 8.0;
                final textScaler = MediaQuery.textScalerOf(context);
                final itemWidth =
                    (constraints.maxWidth -
                        horizontalPadding * 2 -
                        crossAxisSpacing * 2) /
                    3;
                final coverHeight = itemWidth * 4 / 3;
                final titleHeight = textScaler.scale(12) * 1.15;
                final metaHeight = textScaler.scale(11) * 1.15;
                final itemHeight =
                    coverHeight + 6 + titleHeight + 4 + metaHeight + 18;
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    horizontalPadding,
                    16,
                    horizontalPadding,
                    104,
                  ),
                  itemCount: records.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: crossAxisSpacing,
                    mainAxisSpacing: 14,
                    mainAxisExtent: itemHeight,
                  ),
                  itemBuilder: (context, index) => _HistoryMiniCard(
                    record: records[index],
                  ),
                );
              },
            );
          },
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
      (Icons.privacy_tip_outlined, context.t('privacySettings')),
      (Icons.notifications_none, context.t('notifications')),
      (Icons.tune, context.t('playbackTraffic')),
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
            onTap: _showComingSoon,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () async {
              await context.read<UserProvider>().logout();
              if (!context.mounted) {
                return;
              }
              Navigator.of(
                context,
              ).pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
            },
            icon: const Icon(Icons.logout, color: AppTheme.brandRed),
            label: Text(
              context.t('logoutCurrent'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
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
                      tooltip: context.t('back'),
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 18,
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: SizedBox(
                          width: double.infinity,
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
                                _InteractionTabLabel(
                                  text: context.t('myLikes'),
                                ),
                                _InteractionTabLabel(
                                  text: context.t('myFavorites'),
                                ),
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
                    Consumer<LikeProvider>(
                      builder: (context, provider, _) {
                        return _InteractionGrid(dramas: provider.likes);
                      },
                    ),
                    Consumer<FavoriteProvider>(
                      builder: (context, provider, _) {
                        return _InteractionGrid(dramas: provider.favorites);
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

class _InteractionTabLabel extends StatelessWidget {
  const _InteractionTabLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Tab(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(text, maxLines: 1),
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
    if (dramas.isEmpty) {
      return const EmptyView();
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        const horizontalPadding = 18.0;
        const crossAxisSpacing = 18.0;
        const cardPadding = 5.0;
        final itemWidth =
            (constraints.maxWidth - horizontalPadding * 2 - crossAxisSpacing) /
            2;
        final coverWidth = itemWidth - cardPadding * 2;
        final coverHeight = coverWidth * 4 / 3;
        final cardHeight = coverHeight + 34;
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(
            horizontalPadding,
            14,
            horizontalPadding,
            104,
          ),
          itemCount: dramas.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: crossAxisSpacing,
            mainAxisSpacing: 14,
            mainAxisExtent: cardHeight,
          ),
          itemBuilder: (context, index) => DramaCard(
            drama: dramas[index],
            playOnTap: true,
          ),
        );
      },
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
      appBar: AppTopBar(title: context.t('myFavorites')),
      body: SafeArea(
        top: false,
        child: Consumer<FavoriteProvider>(
          builder: (context, provider, _) {
            if (provider.favorites.isEmpty) {
              return EmptyView(
                title: context.t('noFavorites'),
                subtitle: context.t('favoritesEmptySubtitle'),
              );
            }
            return LayoutBuilder(
              builder: (context, constraints) {
                const horizontalPadding = 18.0;
                const crossAxisSpacing = 18.0;
                const cardPadding = 5.0;
                final itemWidth =
                    (constraints.maxWidth -
                        horizontalPadding * 2 -
                        crossAxisSpacing) /
                    2;
                final coverWidth = itemWidth - cardPadding * 2;
                final coverHeight = coverWidth * 4 / 3;
                final cardHeight = coverHeight + 34;
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    horizontalPadding,
                    14,
                    horizontalPadding,
                    104,
                  ),
                  itemCount: provider.favorites.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: crossAxisSpacing,
                    mainAxisSpacing: 14,
                    mainAxisExtent: cardHeight,
                  ),
                  itemBuilder: (context, index) =>
                      DramaCard(
                        drama: provider.favorites[index],
                        playOnTap: true,
                      ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.action});

  final String title;
  final Widget child;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            ?action,
          ],
        ),
        const SizedBox(height: 10),
        child,
      ],
    );
  }
}
