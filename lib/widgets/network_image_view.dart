import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/app_theme.dart';

class NetworkImageView extends StatelessWidget {
  const NetworkImageView({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = 8,
  });

  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final resolvedUrl = AppConstants.resolveResourceUrl(url);
    final radius = BorderRadius.circular(borderRadius);
    if (resolvedUrl.isEmpty) {
      return _Placeholder(width: width, height: height, radius: radius);
    }
    return ClipRRect(
      borderRadius: radius,
      child: CachedNetworkImage(
        imageUrl: resolvedUrl,
        width: width,
        height: height,
        fit: fit,
        placeholder: (_, _) => _Placeholder(
          width: width,
          height: height,
          radius: BorderRadius.zero,
          loading: true,
        ),
        errorWidget: (_, _, _) => _Placeholder(
          width: width,
          height: height,
          radius: BorderRadius.zero,
        ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({
    required this.width,
    required this.height,
    required this.radius,
    this.loading = false,
  });

  final double? width;
  final double? height;
  final BorderRadius radius;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFE9ECF2),
        borderRadius: radius,
      ),
      alignment: Alignment.center,
      child: loading
          ? const SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(
                strokeWidth: 2.6,
                color: AppTheme.primary,
              ),
            )
          : const Icon(
              Icons.movie_filter_outlined,
              color: AppTheme.textSecondary,
            ),
    );
  }
}
