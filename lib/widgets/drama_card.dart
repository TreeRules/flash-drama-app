import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/constants/app_theme.dart';
import '../l10n/app_text.dart';
import '../l10n/backend_text_localizer.dart';
import '../models/drama_model.dart';
import '../providers/category_provider.dart';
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
    final titleText = drama.displayTitle;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onLongPress: () => _showActionMenu(context),
      onTap: () => playOnTap
          ? AppRoutes.toPlay(
              context,
              dramaId: drama.id,
              episodeId: drama.firstEpisodeId > 0
                  ? drama.firstEpisodeId
                  : null,
              episodeNo: drama.firstEpisodeNo > 0
                  ? drama.firstEpisodeNo
                  : null,
              initialDrama: drama,
            )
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
                      top: 8,
                      child: categoryText.isEmpty
                          ? const SizedBox.shrink()
                          : _CornerLabel(text: categoryText),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 2),
            SizedBox(
              height: 20,
              child: Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    titleText,
                    maxLines: 1,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: Colors.white,
                      fontSize: 13,
                      height: 1.0,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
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
                title: Text(
                  context.t('addFavorite'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  ToastUtil.show(
                    AppText.cached(
                      'favoriteAdded',
                    ).replaceFirst(
                      '{title}',
                      BackendTextLocalizer.cachedTitle(drama.displayTitle),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.share_outlined, color: Colors.white),
                title: Text(
                  context.t('share'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  ToastUtil.show(AppText.cached('posterShared'));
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
      return BackendTextLocalizer.category(context, drama.categoryName);
    }
    return BackendTextLocalizer.category(
      context,
      context.watch<CategoryProvider>().categoryNameOf(categoryId),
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
        maxLines: 1,
        overflow: TextOverflow.visible,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 9,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
