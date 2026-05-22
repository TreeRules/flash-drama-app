import 'package:flutter/material.dart';

import '../core/constants/app_theme.dart';

class DramaSearchBar extends StatefulWidget {
  const DramaSearchBar({
    super.key,
    required this.onSubmitted,
    this.hintText = '搜索短剧、演员、剧情',
    this.onTap,
    this.readOnly = false,
  });

  final ValueChanged<String> onSubmitted;
  final String hintText;
  final VoidCallback? onTap;
  final bool readOnly;

  @override
  State<DramaSearchBar> createState() => _DramaSearchBarState();
}

class _DramaSearchBarState extends State<DramaSearchBar> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      readOnly: widget.readOnly,
      onTap: widget.onTap,
      textInputAction: TextInputAction.search,
      onSubmitted: widget.onSubmitted,
      decoration: InputDecoration(
        hintText: widget.hintText,
        prefixIcon: const Icon(Icons.search, color: AppTheme.textSecondary),
        suffixIcon: IconButton(
          tooltip: '清空',
          icon: const Icon(Icons.close, size: 18),
          onPressed: () {
            _controller.clear();
            widget.onSubmitted('');
          },
        ),
      ),
    );
  }
}
