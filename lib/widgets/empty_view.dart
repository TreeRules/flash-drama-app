import 'package:flutter/material.dart';

import '../core/constants/app_theme.dart';

class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    this.title = '暂无数据',
    this.subtitle = '',
    this.onRetry,
  });

  final String title;
  final String subtitle;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.inbox_outlined,
              size: 56,
              color: AppTheme.textSecondary,
            ),
            const SizedBox(height: 12),
            Text(
              '暂无数据',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('刷新'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
