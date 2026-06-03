import 'package:flutter/material.dart';

import '../core/constants/app_theme.dart';
import '../l10n/app_text.dart';
import '../l10n/backend_text_localizer.dart';
import '../models/category_model.dart';

class CategoryTags extends StatelessWidget {
  const CategoryTags({
    super.key,
    required this.categories,
    required this.selectedCategoryId,
    required this.onSelected,
  });

  final List<CategoryModel> categories;
  final int? selectedCategoryId;
  final ValueChanged<int?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        itemCount: categories.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isAll = index == 0;
          final category = isAll ? null : categories[index - 1];
          final id = category?.id;
          final selected = selectedCategoryId == id;
          return ChoiceChip(
            label: Text(
              isAll
                  ? context.t('all')
                  : BackendTextLocalizer.category(context, category!.name),
            ),
            selected: selected,
            showCheckmark: false,
            selectedColor: AppTheme.brandRed,
            backgroundColor: AppTheme.cardBg,
            side: const BorderSide(color: AppTheme.border),
            labelStyle: TextStyle(
              color: selected ? Colors.white : AppTheme.textPrimary,
              fontWeight: FontWeight.w900,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            onSelected: (_) => onSelected(id),
          );
        },
      ),
    );
  }
}
