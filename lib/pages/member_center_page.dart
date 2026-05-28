import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_theme.dart';
import '../models/user_model.dart';
import '../providers/user_provider.dart';
import '../utils/toast_util.dart';
import '../widgets/app_top_bar.dart';

class MemberCenterPage extends StatelessWidget {
  const MemberCenterPage({super.key});

  static const _plans = [
    _MemberPlan(name: '月卡', period: '30 天', cnyPrice: 28, usdPrice: 3.99),
    _MemberPlan(name: '季卡', period: '90 天', cnyPrice: 78, usdPrice: 10.99),
    _MemberPlan(name: '年卡', period: '365 天', cnyPrice: 198, usdPrice: 29.99),
  ];

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: const AppTopBar(title: '会员中心'),
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppTheme.pageGradient),
        child: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
            children: [
              _MemberHero(user: user),
              const SizedBox(height: 18),
              const _RecommendedTools(),
              const SizedBox(height: 20),
              const _SectionTitle(title: '会员套餐'),
              const SizedBox(height: 12),
              for (final plan in _plans) ...[
                _PlanTile(
                  plan: plan,
                  tone: plan.name == '季卡' ? _PlanTone.lavender : _PlanTone.gold,
                ),
                const SizedBox(height: 14),
              ],
              const SizedBox(height: 8),
              const _SectionTitle(title: '核心权益'),
              const SizedBox(height: 10),
              const _BenefitGrid(),
            ],
          ),
        ),
      ),
    );
  }
}

class _GroupBuyPage extends StatelessWidget {
  const _GroupBuyPage({required this.plan});

  final _MemberPlan plan;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    final coinBalance = user?.coinBalance ?? 0;
    final rebateRate = coinBalance >= 100 ? '20%' : '10%';
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppTopBar(title: '${plan.name}拼团'),
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppTheme.pageGradient),
        child: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF431820),
                      Color(0xFF2D0D12),
                    ],
                    stops: [0, 1],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${plan.name} · 拼团 5 折',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        Text(
                          plan.groupPriceText(context),
                          style: const TextStyle(
                            color: AppTheme.brandGold,
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const _ProgressLabel(current: 0, target: 5),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        minHeight: 8,
                        value: 0,
                        backgroundColor: Colors.white.withValues(alpha: 0.12),
                        color: AppTheme.brandGold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      '当前暂无成员，发起后邀请好友加入即可成团。',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const _SectionTitle(title: '团长返利规则'),
              const SizedBox(height: 10),
              _RuleTile(
                icon: Icons.savings_outlined,
                title: '基础返利',
                subtitle: '成团后团长获得实付金额 10% 返利',
                active: true,
              ),
              const SizedBox(height: 10),
              _RuleTile(
                icon: Icons.local_fire_department,
                title: '持币翻倍',
                subtitle: '持币 >= 100 枚时，团长返利翻倍至 20%',
                active: coinBalance >= 100,
              ),
              const SizedBox(height: 12),
              Text(
                '当前持币 $coinBalance 枚 · 本次团长返利比例 $rebateRate',
                style: const TextStyle(
                  color: AppTheme.brandGold,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: () => ToastUtil.show('支付通道接入后即可发起拼团'),
                icon: const Icon(Icons.group_add),
                label: const Text('发起拼团'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MemberHero extends StatelessWidget {
  const _MemberHero({required this.user});

  final UserModel? user;

  @override
  Widget build(BuildContext context) {
    final coinBalance = user?.coinBalance ?? 0;
    return Container(
      constraints: const BoxConstraints(minHeight: 174),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF342046), Color(0xFF241530)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Color(0xFF4B3262)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'FlashDrama VIP',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Color(0xFFECCFA3),
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '已开通会员 · 持币 $coinBalance 枚',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFFCDB7A6),
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF3D2750), Color(0xFF2A1838)],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Color(0xFF5A3B70)),
            ),
            child: const Row(
              children: [
                Icon(Icons.all_inclusive, color: Color(0xFFE8C37F), size: 18),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '无限观看 · 去广告',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            '购买成功后自动刷新个人中心权益。',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Color(0xFFCDB7A6),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecommendedTools extends StatelessWidget {
  const _RecommendedTools();

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.task_alt, '我的任务'),
      (Icons.account_balance_wallet, '我的收益'),
      (Icons.movie_filter, '热门短剧'),
      (Icons.copyright, '版权权益'),
    ];
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '✦ 推荐权益 ✦',
                style: TextStyle(
                  color: Color(0xFFE8C37F),
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final item in items)
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFF5C3039), Color(0xFF3A1A20)],
                          ),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.white10),
                        ),
                        child: Icon(
                          item.$1,
                          color: const Color(0xFFE8C37F),
                          size: 22,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        item.$2,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFFD8C7BC),
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PlanTile extends StatelessWidget {
  const _PlanTile({required this.plan, required this.tone});

  final _MemberPlan plan;
  final _PlanTone tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 132,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: tone.colors,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tone.borderColor),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: -15,
            left: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.58),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(9),
                  bottomRight: Radius.circular(9),
                ),
              ),
              child: const Text(
                'Tahap',
                style: TextStyle(
                  color: Color(0xFF6B4B3C),
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          Positioned(
            top: 12,
            left: 0,
            child: Text(
              'VIP ${plan.name}',
              style: TextStyle(
                color: tone.titleColor,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          Positioned(
            top: 48,
            left: 0,
            child: Text(
              '会员时长：${plan.period}',
              style: const TextStyle(
                color: Color(0xFF5D4B43),
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Positioned(
            top: 75,
            left: 0,
            child: Text(
              '可获得：${plan.rewardText}',
              style: const TextStyle(
                color: Color(0xFF5D4B43),
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Positioned(
            top: 22,
            right: 0,
            child: Text(
              plan.priceText(context),
              style: const TextStyle(
                color: Color(0xFF332321),
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 4,
            child: FilledButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => _GroupBuyPage(plan: plan)),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: tone.buttonColor,
                foregroundColor: Colors.white,
                minimumSize: const Size(94, 38),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              child: const Text('开通'),
            ),
          ),
        ],
      ),
    );
  }
}

enum _PlanTone {
  gold,
  lavender;

  List<Color> get colors {
    switch (this) {
      case _PlanTone.lavender:
        return const [Color(0xFFE0D9FF), Color(0xFFC9C7FF)];
      case _PlanTone.gold:
        return const [Color(0xFFFFE2B5), Color(0xFFE7B56F)];
    }
  }

  Color get borderColor {
    switch (this) {
      case _PlanTone.lavender:
        return const Color(0xFFBAB0F7);
      case _PlanTone.gold:
        return const Color(0xFFE8C783);
    }
  }

  Color get titleColor {
    switch (this) {
      case _PlanTone.lavender:
        return const Color(0xFF5B4FD3);
      case _PlanTone.gold:
        return const Color(0xFF8B4F24);
    }
  }

  Color get buttonColor {
    switch (this) {
      case _PlanTone.lavender:
        return const Color(0xFF8537E8);
      case _PlanTone.gold:
        return const Color(0xFFFF7A2D);
    }
  }
}

class _BenefitGrid extends StatelessWidget {
  const _BenefitGrid();

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.all_inclusive, '无限观看'),
      (Icons.block, '去广告'),
      (Icons.workspace_premium, '持币即会员'),
      (Icons.groups_2_outlined, '团长返利'),
    ];
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final item in items)
          SizedBox(
            width: (MediaQuery.sizeOf(context).width - 46) / 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.070),
                    Colors.white.withValues(alpha: 0.048),
                  ],
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withValues(alpha: 0.09)),
              ),
              child: Row(
                children: [
                  Icon(item.$1, color: AppTheme.brandGold, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.$2,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _RuleTile extends StatelessWidget {
  const _RuleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.active,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.070),
            Colors.white.withValues(alpha: 0.048),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: active
              ? AppTheme.brandGold.withValues(alpha: 0.34)
              : Colors.white.withValues(alpha: 0.09),
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: active ? AppTheme.brandGold : AppTheme.textSecondary,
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
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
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

class _ProgressLabel extends StatelessWidget {
  const _ProgressLabel({required this.current, required this.target});

  final int current;
  final int target;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Text(
            '当前拼团人数',
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        Text(
          '$current/$target',
          style: const TextStyle(
            color: AppTheme.brandGold,
            fontSize: 14,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.w900,
      ),
    );
  }
}

class _MemberPlan {
  const _MemberPlan({
    required this.name,
    required this.period,
    required this.cnyPrice,
    required this.usdPrice,
  });

  final String name;
  final String period;
  final double cnyPrice;
  final double usdPrice;

  String get rewardText {
    switch (name) {
      case '年卡':
        return '18000 积分';
      case '季卡':
        return '11700 积分';
      default:
        return '3600 积分';
    }
  }

  String priceText(BuildContext context) => _currencyText(context, 1);

  String groupPriceText(BuildContext context) => _currencyText(context, 0.5);

  String _currencyText(BuildContext context, double multiplier) {
    final locale = Localizations.localeOf(context);
    if (locale.countryCode == 'CN' || locale.languageCode == 'zh') {
      final amount = cnyPrice * multiplier;
      return amount == amount.roundToDouble()
          ? '¥${amount.toStringAsFixed(0)}'
          : '¥${amount.toStringAsFixed(2)}';
    }
    final amount = usdPrice * multiplier;
    return '\$${amount.toStringAsFixed(2)}';
  }
}
