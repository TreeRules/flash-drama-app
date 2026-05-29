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
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF4A1010).withValues(alpha: 0.88),
        border: Border.all(color: const Color(0xFF9E3434).withValues(alpha: 0.52)),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF8B1E1E).withValues(alpha: 0.18),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: AppTheme.textSecondary, size: 21),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _controller,
              readOnly: widget.readOnly,
              onTap: widget.onTap,
              textInputAction: TextInputAction.search,
              onSubmitted: widget.onSubmitted,
              decoration: InputDecoration(
                hintText: widget.hintText,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                contentPadding: EdgeInsets.zero,
                isDense: true,
              ),
            ),
          ),
          IconButton(
            tooltip: '清空',
            icon: const Icon(Icons.close, size: 18),
            onPressed: () {
              _controller.clear();
              widget.onSubmitted('');
            },
          ),
        ],
      ),
    );
  }
}
