import 'dart:io';

import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';

ImageProvider? avatarImageProvider(String avatarUrl) {
  final trimmed = avatarUrl.trim();
  if (trimmed.isEmpty) {
    return null;
  }

  final file = File(trimmed);
  if (file.existsSync()) {
    return FileImage(file);
  }

  final resolvedUrl = AppConstants.resolveResourceUrl(trimmed);
  if (resolvedUrl.isEmpty) {
    return null;
  }
  return NetworkImage(resolvedUrl);
}
