import 'package:flutter/material.dart';

import '../core/constants/app_theme.dart';
import '../l10n/app_text.dart';
import '../utils/toast_util.dart';
import '../widgets/app_top_bar.dart';
import '../widgets/empty_view.dart';

class WelfarePage extends StatefulWidget {
  const WelfarePage({super.key});

  @override
  State<WelfarePage> createState() => _WelfarePageState();
}

class _WelfarePageState extends State<WelfarePage> {
  static const double _exchangeCost = 200;

  final double _contribution = 342.5;
  final int _coins = 1250;

  void _showExchangeUnderDevelopment() {
    ToastUtil.show(AppText.cached('featureUnderDevelopment'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 96),
          children: [
            Row(
              children: [
                const Icon(Icons.card_giftcard, color: AppTheme.brandGold),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.t('welfareCenter'),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              context.t('welfareSlogan'),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 18),
            _MiningPanel(
              contribution: _contribution,
              coins: _coins,
              exchangeCost: _exchangeCost,
              onExchange: _showExchangeUnderDevelopment,
            ),
            const SizedBox(height: 18),
            const _DailyTasks(),
          ],
        ),
      ),
    );
  }
}

class _MiningPanel extends StatelessWidget {
  const _MiningPanel({
    required this.contribution,
    required this.coins,
    required this.exchangeCost,
    required this.onExchange,
  });

  final double contribution;
  final int coins;
  final double exchangeCost;
  final VoidCallback onExchange;

  @override
  Widget build(BuildContext context) {
    final readyCount = contribution ~/ exchangeCost;
    final currentProgress = contribution >= exchangeCost
        ? exchangeCost
        : contribution;
    final progress = (currentProgress / exchangeCost)
        .clamp(0.0, 1.0)
        .toDouble();

    return _PanelCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.t('contributionBalance'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
              Text(
                context.t('todayGain'),
                style: const TextStyle(
                  color: AppTheme.brandGold,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            contribution.toStringAsFixed(2),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _BalancePill(
                  label: context.t('flashCoin'),
                  value: '$coins ${context.t('coinUnit')}',
                  icon: Icons.local_fire_department,
                  color: Colors.orangeAccent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _BalancePill(
                  label: context.t('exchangeable'),
                  value: '$readyCount ${context.t('coinUnit')}',
                  icon: Icons.currency_exchange,
                  color: AppTheme.brandGold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: progress,
            color: AppTheme.brandGold,
            backgroundColor: AppTheme.border,
          ),
          const SizedBox(height: 8),
          Text(
            context
                .t('exchangeProgress')
                .replaceFirst('{current}', currentProgress.toStringAsFixed(1))
                .replaceFirst('{cost}', exchangeCost.toStringAsFixed(0)),
            style: const TextStyle(color: AppTheme.textDim, fontSize: 10),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onExchange,
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.brandGold,
                foregroundColor: AppTheme.darkBg,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  context.t('exchangeFlashCoin'),
                  maxLines: 1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BalancePill extends StatelessWidget {
  const _BalancePill({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.textDim,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ContributionRankingPage extends StatelessWidget {
  const ContributionRankingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _visibleRankingGroups.length,
      child: Scaffold(
        appBar: AppTopBar(title: context.t('contributionRanking')),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.fromLTRB(18, 8, 18, 12),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppTheme.cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.border),
                ),
                child: TabBar(
                  dividerColor: Colors.transparent,
                  indicator: BoxDecoration(
                    color: AppTheme.brandGold,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelColor: AppTheme.darkBg,
                  unselectedLabelColor: AppTheme.textSecondary,
                  labelStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                  tabs: [
                    for (final group in _visibleRankingGroups)
                      Tab(text: context.t(group.labelKey)),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    for (final group in _visibleRankingGroups)
                      _RankingList(ranks: group.ranks),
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

class _RankingList extends StatelessWidget {
  const _RankingList({required this.ranks});

  final List<_RankItem> ranks;

  @override
  Widget build(BuildContext context) {
    if (ranks.isEmpty) {
      return Center(
        child: EmptyView(
          title: context.t('noRankingData'),
          subtitle: context.t('rankingEmptySubtitle'),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 104),
      children: [
        _PanelCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.t('contributionRanking'),
                style: const TextStyle(
                  color: AppTheme.brandGold,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              ...ranks.map(
                (rank) => _RankTile(
                  place: rank.place,
                  name: rank.name,
                  value: rank.value,
                  highlighted: rank.highlighted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RankingGroup {
  const _RankingGroup({required this.labelKey, required this.ranks});

  final String labelKey;
  final List<_RankItem> ranks;
}

class _RankItem {
  const _RankItem(
    this.place,
    this.name,
    this.value,
  ) : highlighted = false;

  final int place;
  final String name;
  final double value;
  final bool highlighted;
}

const _visibleRankingGroups = [
  _RankingGroup(labelKey: 'daily', ranks: []),
  _RankingGroup(labelKey: 'monthly', ranks: []),
  _RankingGroup(labelKey: 'quarterly', ranks: []),
  _RankingGroup(labelKey: 'yearly', ranks: []),
];

class _RankTile extends StatelessWidget {
  const _RankTile({
    required this.place,
    required this.name,
    required this.value,
    required this.highlighted,
  });

  final int place;
  final String name;
  final double value;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: highlighted
            ? AppTheme.brandGold.withValues(alpha: 0.12)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlighted
              ? AppTheme.brandGold.withValues(alpha: 0.28)
              : Colors.white.withValues(alpha: 0.06),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: place <= 3
                  ? AppTheme.brandGold.withValues(alpha: 0.18)
                  : Colors.white.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Text(
              '$place',
              style: TextStyle(
                color: place <= 3 ? AppTheme.brandGold : AppTheme.textDim,
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Text(
            '+${value.toStringAsFixed(1)}',
            style: const TextStyle(
              color: AppTheme.brandGold,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _DailyTasks extends StatelessWidget {
  const _DailyTasks();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.t('dailyMiningTasks'),
          style: const TextStyle(
            color: AppTheme.brandGold,
            fontSize: 12,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          decoration: BoxDecoration(
            color: AppTheme.cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.border),
          ),
          child: const Text(
            '\u6682\u65e0\u4efb\u52a1',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _PanelCard extends StatelessWidget {
  const _PanelCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: child,
    );
  }
}
