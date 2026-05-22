import 'package:flutter/material.dart';

import '../core/constants/app_theme.dart';
import '../utils/toast_util.dart';
import '../widgets/app_top_bar.dart';

class WelfarePage extends StatefulWidget {
  const WelfarePage({super.key});

  @override
  State<WelfarePage> createState() => _WelfarePageState();
}

class _WelfarePageState extends State<WelfarePage> {
  static const double _exchangeCost = 200;

  double _contribution = 342.5;
  int _coins = 1250;
  bool _exchanging = false;

  Future<void> _exchange() async {
    if (_contribution < _exchangeCost) {
      ToastUtil.show('未达到最低兑换点数');
      return;
    }
    setState(() => _exchanging = true);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) {
      return;
    }
    setState(() {
      _contribution -= _exchangeCost;
      _coins += 1;
      _exchanging = false;
    });
    ToastUtil.show('兑换成功，1 枚闪燃币已存入钱包');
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
                    '福利中心',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: '排行榜',
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ContributionRankingPage(),
                      ),
                    );
                  },
                  style: IconButton.styleFrom(
                    backgroundColor: AppTheme.cardBg.withValues(alpha: 0.76),
                    side: const BorderSide(color: Colors.white12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(
                    Icons.leaderboard_outlined,
                    color: AppTheme.brandGold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            const Text(
              '持有即会员，消费即挖矿，持币享永久权益',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 18),
            _MiningPanel(
              contribution: _contribution,
              coins: _coins,
              exchangeCost: _exchangeCost,
              exchanging: _exchanging,
              onExchange: _exchange,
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
    required this.exchanging,
    required this.onExchange,
  });

  final double contribution;
  final int coins;
  final double exchangeCost;
  final bool exchanging;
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
            children: const [
              Expanded(
                child: Text(
                  '我的贡献值余额',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                ),
              ),
              Text(
                '今日 +28.5',
                style: TextStyle(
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
                  label: '闪燃币',
                  value: '$coins 枚',
                  icon: Icons.local_fire_department,
                  color: Colors.orangeAccent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _BalancePill(
                  label: '可兑换',
                  value: '$readyCount 枚',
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
            '本次兑换进度：${currentProgress.toStringAsFixed(1)} / ${exchangeCost.toStringAsFixed(0)} 贡献点',
            style: const TextStyle(color: AppTheme.textDim, fontSize: 10),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: exchanging ? null : onExchange,
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.brandGold,
                foregroundColor: AppTheme.darkBg,
              ),
              child: Text(exchanging ? '智能合约交互中...' : '兑换闪燃币'),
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
      length: _rankingGroups.length,
      child: Scaffold(
        appBar: const AppTopBar(title: '贡献值排行榜'),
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
                    for (final group in _rankingGroups) Tab(text: group.label),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    for (final group in _rankingGroups)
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
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 104),
      children: [
        _PanelCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '贡献值排行',
                style: TextStyle(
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
  const _RankingGroup({required this.label, required this.ranks});

  final String label;
  final List<_RankItem> ranks;
}

class _RankItem {
  const _RankItem(
    this.place,
    this.name,
    this.value, {
    this.highlighted = false,
  });

  final int place;
  final String name;
  final double value;
  final bool highlighted;
}

const _rankingGroups = [
  _RankingGroup(
    label: '每日',
    ranks: [
      _RankItem(1, '星河追剧官', 96.5),
      _RankItem(2, '闪燃用户', 88.0, highlighted: true),
      _RankItem(3, '短剧收藏家', 76.5),
      _RankItem(4, '夜猫观影团', 62.0),
      _RankItem(5, '黄金海岸', 54.5),
    ],
  ),
  _RankingGroup(
    label: '每月',
    ranks: [
      _RankItem(1, '追光会员', 2480.0),
      _RankItem(2, '闪燃用户', 2216.5, highlighted: true),
      _RankItem(3, '剧场领航员', 1988.0),
      _RankItem(4, '都市爽剧控', 1760.5),
      _RankItem(5, '高能剪辑师', 1512.0),
    ],
  ),
  _RankingGroup(
    label: '季度',
    ranks: [
      _RankItem(1, '黄金海岸', 6980.0),
      _RankItem(2, '追剧合伙人', 6422.5),
      _RankItem(3, '闪燃用户', 6158.0, highlighted: true),
      _RankItem(4, '短剧收藏家', 5804.5),
      _RankItem(5, '星河追剧官', 5360.0),
    ],
  ),
  _RankingGroup(
    label: '每年',
    ranks: [
      _RankItem(1, '闪燃用户', 28360.0, highlighted: true),
      _RankItem(2, '剧王守护者', 27120.5),
      _RankItem(3, '长线会员', 26388.0),
      _RankItem(4, '星河追剧官', 24950.5),
      _RankItem(5, '夜猫观影团', 23008.0),
    ],
  ),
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
    final tasks = const [
      ('每日签到打卡', '+5 贡献点', true),
      ('观看短剧 20 分钟', '+15 贡献点', false),
      ('邀请好友拼团', '+50 贡献点', false),
      ('观看 3 条激励广告', '+12 贡献点', false),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '每日挖矿任务',
          style: TextStyle(
            color: AppTheme.brandGold,
            fontSize: 12,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 10),
        ...tasks.map(
          (task) => _TaskTile(title: task.$1, reward: task.$2, done: task.$3),
        ),
      ],
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({
    required this.title,
    required this.reward,
    required this.done,
  });

  final String title;
  final String reward;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: done
                  ? AppTheme.success.withValues(alpha: 0.18)
                  : AppTheme.brandRed.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              done ? Icons.check : Icons.play_arrow,
              color: done ? AppTheme.success : AppTheme.brandRed,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '奖励：$reward',
                  style: const TextStyle(
                    color: AppTheme.brandGold,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: done ? null : () => ToastUtil.show('正在跳转任务页面'),
            child: Text(done ? '已完成' : '去完成'),
          ),
        ],
      ),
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
