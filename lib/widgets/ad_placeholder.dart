import 'package:flutter/material.dart';

import '../core/constants/app_theme.dart';
import '../l10n/app_text.dart';

class AdPlaceholder extends StatelessWidget {
  const AdPlaceholder({super.key, this.title});

  final String? title;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 76,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3D4),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFFD57A)),
      ),
      child: Row(
        children: [
          const Icon(Icons.campaign_outlined, color: AppTheme.accent),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title ?? context.t('adSlot'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: const Color(0xFF7A5300),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
