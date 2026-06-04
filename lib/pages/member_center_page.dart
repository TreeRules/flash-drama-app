import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/member_api.dart';
import '../core/constants/app_theme.dart';
import '../l10n/app_text.dart';
import '../models/member_plan_model.dart';
import '../models/user_model.dart';
import '../providers/user_provider.dart';
import '../utils/toast_util.dart';
import '../widgets/app_top_bar.dart';
import '../widgets/empty_view.dart';

class MemberCenterPage extends StatefulWidget {
  const MemberCenterPage({super.key});

  @override
  State<MemberCenterPage> createState() => _MemberCenterPageState();
}

class _MemberCenterPageState extends State<MemberCenterPage> {
  late final Future<List<MemberPlanModel>> _plansFuture;

  @override
  void initState() {
    super.initState();
    _plansFuture = MemberApi.fetchPlans();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppTopBar(title: context.t('memberCenter')),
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
              _SectionTitle(title: context.t('memberPlans')),
              const SizedBox(height: 12),
              FutureBuilder<List<MemberPlanModel>>(
                future: _plansFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 28),
                      child: Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      ),
                    );
                  }
                  final plans = snapshot.data ?? const <MemberPlanModel>[];
                  if (plans.isEmpty) {
                    return EmptyView(
                      title: context.t('noData'),
                      subtitle: context.t('memberPlans'),
                    );
                  }
                  return Column(
                    children: [
                      for (var index = 0; index < plans.length; index++) ...[
                        _PlanTile(
                          plan: plans[index],
                          tone: index == 1
                              ? _PlanTone.lavender
                              : _PlanTone.gold,
                        ),
                        const SizedBox(height: 14),
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: 8),
              _SectionTitle(title: context.t('coreRights')),
              const SizedBox(height: 10),
              const _BenefitGrid(),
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
    final isMember = user?.memberActive == true;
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
            context
                .t(isMember ? 'memberOpenedCoins' : 'memberClosedCoins')
                .replaceFirst('{coins}', '$coinBalance'),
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
            child: Row(
              children: [
                const Icon(
                  Icons.all_inclusive,
                  color: Color(0xFFE8C37F),
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isMember
                        ? '${context.t('unlimitedWatch')} 路 ${context.t('adFree')}'
                        : context.t('openMemberAdFree'),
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
          Text(
            isMember
                ? context.t('memberRightsActive')
                : context.t('memberRightsInactive'),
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
    final items = [
      (Icons.task_alt, context.t('myTasks')),
      (Icons.account_balance_wallet, context.t('myEarnings')),
      (Icons.movie_filter, context.t('hotDramas')),
      (Icons.copyright, context.t('copyrightBenefits')),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                context.t('recommendedBenefits'),
                style: const TextStyle(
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

  final MemberPlanModel plan;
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
              child: Text(
                context.t('planLevel'),
                style: const TextStyle(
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
              _planNameText(context, plan),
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
              context
                  .t('memberDuration')
                  .replaceFirst(
                    '{period}',
                    context
                        .t('daysCount')
                        .replaceFirst('{days}', '${plan.durationDays}'),
                  ),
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
              plan.adFree ? context.t('adFree') : context.t('openToEnjoy'),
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
              plan.priceText,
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
              onPressed: () => _confirmDirectPayment(context, plan),
              style: FilledButton.styleFrom(
                backgroundColor: tone.buttonColor,
                foregroundColor: Colors.white,
                minimumSize: const Size(94, 38),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(context.t('open'), maxLines: 1),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> _confirmDirectPayment(
  BuildContext context,
  MemberPlanModel plan,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        backgroundColor: const Color(0xFF2A090D),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          context.t('confirmOpenMemberTitle'),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 19,
            fontWeight: FontWeight.w900,
          ),
        ),
        content: Text(
          context
              .t('confirmOpenMemberMessage')
              .replaceFirst('{plan}', _planNameText(context, plan))
              .replaceFirst(
                '{days}',
                context
                    .t('daysCount')
                    .replaceFirst('{days}', '${plan.durationDays}'),
              )
              .replaceFirst('{price}', plan.priceText),
          style: const TextStyle(
            color: AppTheme.textSecondary,
            height: 1.45,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            style: TextButton.styleFrom(
              backgroundColor: const Color(0xFF4B1A21),
              foregroundColor: AppTheme.textSecondary,
              minimumSize: const Size(76, 42),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(context.t('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.brandGold,
              foregroundColor: const Color(0xFF321015),
            ),
            child: Text(context.t('confirm')),
          ),
        ],
      );
    },
  );
  if (confirmed != true || !context.mounted) {
    return;
  }
  await _startDirectPayment(context, plan);
}

Future<void> _startDirectPayment(
  BuildContext context,
  MemberPlanModel plan,
) async {
  await context.read<UserProvider>().activateLocalMembership(
    days: plan.durationDays,
    memberLevel: plan.memberLevel,
  );
  if (!context.mounted) {
    return;
  }
  ToastUtil.show(context.t('memberOpenSuccess'));
}

String _planNameText(BuildContext context, MemberPlanModel plan) {
  final name = plan.displayName.trim();
  final normalized = name.toLowerCase();
  if (plan.durationDays >= 330 ||
      name.contains('年') ||
      normalized.contains('year')) {
    return context.t('yearMemberPlan');
  }
  if (plan.durationDays >= 80 ||
      name.contains('季') ||
      normalized.contains('season') ||
      normalized.contains('quarter')) {
    return context.t('seasonMemberPlan');
  }
  if (plan.durationDays >= 25 ||
      name.contains('月') ||
      normalized.contains('month')) {
    return context.t('monthMemberPlan');
  }
  return name;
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
    final items = [
      (Icons.all_inclusive, context.t('unlimitedWatch')),
      (Icons.block, context.t('adFree')),
      (Icons.workspace_premium, context.t('coinAsMember')),
      (Icons.groups_2_outlined, context.t('teamRebate')),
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

