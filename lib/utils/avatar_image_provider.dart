import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';

ImageProvider? avatarImageProvider(String avatarUrl, {int? cacheSize}) {
  final trimmed = avatarUrl.trim();
  if (trimmed.isEmpty) {
    return null;
  }

  final file = File(trimmed);
  if (file.existsSync()) {
    final fileImage = FileImage(file);
    if (cacheSize == null) {
      return fileImage;
    }
    return ResizeImage(fileImage, width: cacheSize, height: cacheSize);
  }

  final resolvedUrl = AppConstants.resolveResourceUrl(trimmed);
  if (resolvedUrl.isEmpty) {
    return null;
  }
  return CachedNetworkImageProvider(
    resolvedUrl,
    maxWidth: cacheSize,
    maxHeight: cacheSize,
  );
}
