import 'package:flutter/material.dart';

import '../api/drama_api.dart';
import '../core/constants/app_theme.dart';
import '../models/drama_model.dart';
import '../widgets/drama_card.dart';
import '../widgets/empty_view.dart';
import '../widgets/loading_view.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _controller = TextEditingController();
  final List<DramaModel> _results = [];
  bool _loading = false;
  bool _searched = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit([String? keyword]) async {
    final text = (keyword ?? _controller.text).trim();
    if (text.isEmpty || _loading) {
      return;
    }
    setState(() {
      _loading = true;
      _searched = true;
    });
    try {
      final page = await DramaApi.fetchList(keyword: text, pageSize: 20);
      if (!mounted) {
        return;
      }
      setState(() {
        _results
          ..clear()
          ..addAll(page.list);
      });
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: _SearchHeader(
                controller: _controller,
                onSubmitted: _submit,
              ),
            ),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const LoadingView(message: '正在搜索短剧');
    }
    if (!_searched) {
      return const EmptyView(title: '搜索短剧', subtitle: '输入关键词后会显示后端返回的真实短剧');
    }
    if (_results.isEmpty) {
      return EmptyView(title: '暂无搜索结果', subtitle: '后端没有返回匹配短剧', onRetry: _submit);
    }
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 104),
      itemCount: _results.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 18,
        mainAxisSpacing: 14,
        mainAxisExtent: 294,
      ),
      itemBuilder: (context, index) => DramaCard(drama: _results[index]),
    );
  }
}

class _SearchHeader extends StatelessWidget {
  const _SearchHeader({required this.controller, required this.onSubmitted});

  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: '返回',
          onPressed: () => Navigator.of(context).maybePop(),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.tightFor(width: 38, height: 44),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
        ),
        Expanded(
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF2A0707).withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.search,
                  color: AppTheme.textSecondary,
                  size: 21,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: controller,
                    textInputAction: TextInputAction.search,
                    onSubmitted: onSubmitted,
                    decoration: const InputDecoration(
                      hintText: '搜索短剧、演员、剧情',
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
                  onPressed: controller.clear,
                  icon: const Icon(Icons.close, size: 18),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        TextButton(
          onPressed: () => onSubmitted(controller.text),
          style: TextButton.styleFrom(
            backgroundColor: AppTheme.brandRed.withValues(alpha: 0.34),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            minimumSize: const Size(0, 38),
          ),
          child: const Text(
            '搜索',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
          ),
        ),
      ],
    );
  }
}
