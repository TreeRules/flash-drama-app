import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/constants/app_theme.dart';
import '../models/drama_model.dart';
import '../providers/category_provider.dart';
import '../utils/data_converter.dart';
import '../utils/toast_util.dart';
import 'network_image_view.dart';

class DramaCard extends StatelessWidget {
  const DramaCard({
    super.key,
    required this.drama,
    this.compact = false,
    this.playOnTap = false,
  });

  final DramaModel drama;
  final bool compact;
  final bool playOnTap;

  @override
  Widget build(BuildContext context) {
    final categoryText = _categoryText(context, drama.categoryId);

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onLongPress: () => _showActionMenu(context),
      onTap: () => playOnTap
          ? AppRoutes.toPlay(context, dramaId: drama.id)
          : AppRoutes.toDetail(context, dramaId: drama.id, initialDrama: drama),
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: const Color(0xFF30090D).withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF5A1C24)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 14,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 3 / 4,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    NetworkImageView(
                      url: drama.coverUrl,
                      borderRadius: 0,
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.10),
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.62),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 8,
                      right: 8,
                      top: 8,
                      child: Row(
                        children: [
                          if (categoryText.isNotEmpty)
                            _CornerLabel(text: categoryText),
                          const Spacer(),
                          _RatingLabel(score: drama.score),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 2),
            SizedBox(
              height: 18,
              child: Text(
                drama.displayTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Colors.white,
                  fontSize: 13,
                  height: 1.0,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            SizedBox(
              height: 18,
              child: Row(
                children: [
                  _AccessLabel(text: _accessText(drama)),
                  const Spacer(),
                  const Icon(
                    Icons.local_fire_department,
                    color: AppTheme.brandGold,
                    size: 13,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    _playText(drama),
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showActionMenu(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.cardBg,
      barrierColor: Colors.black54,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.star, color: AppTheme.brandGold),
                title: const Text(
                  '加入收藏',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  ToastUtil.show('已加入收藏：${drama.displayTitle}');
                },
              ),
              ListTile(
                leading: const Icon(Icons.share_outlined, color: Colors.white),
                title: const Text(
                  '分享',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  ToastUtil.show('分享海报已生成');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _categoryText(BuildContext context, int categoryId) {
    if (drama.categoryName.isNotEmpty) {
      return drama.categoryName;
    }
    return context.watch<CategoryProvider>().categoryNameOf(categoryId);
  }

  String _accessText(DramaModel drama) {
    if (drama.supportMember == 1 || drama.defaultEpisodeCoin > 0) {
      return '会员';
    }
    return '免费';
  }

  String _playText(DramaModel drama) {
    final count = drama.playCount > 0
        ? drama.playCount
        : (drama.heatScore > 0 ? drama.heatScore : 98000);
    return DataConverter.countText(count);
  }
}

class _AccessLabel extends StatelessWidget {
  const _AccessLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final isMember = text == '会员';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: isMember
            ? AppTheme.brandGold.withValues(alpha: 0.16)
            : Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: isMember
              ? AppTheme.brandGold.withValues(alpha: 0.42)
              : Colors.white.withValues(alpha: 0.32),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: isMember ? AppTheme.brandGold : Colors.white,
          fontSize: 9,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _CornerLabel extends StatelessWidget {
  const _CornerLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: AppTheme.brandRed,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 9,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _RatingLabel extends StatelessWidget {
  const _RatingLabel({required this.score});

  final double score;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          const Icon(Icons.star, color: AppTheme.brandGold, size: 10),
          const SizedBox(width: 2),
          Text(
            score > 0 ? score.toStringAsFixed(1) : '9.8',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 9,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}
