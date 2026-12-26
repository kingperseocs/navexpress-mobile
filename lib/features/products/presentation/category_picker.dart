import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/text/normalize.dart';
import '../../stock/domain/catalog.dart';
import '../../stock/presentation/category_look.dart';

/// Looks like the other inputs; opens a list to choose from.
class CategoryField extends StatelessWidget {
  const CategoryField({
    super.key,
    required this.categories,
    required this.value,
    required this.onChanged,
  });

  final List<Category> categories;
  final Category? value;
  final ValueChanged<Category> onChanged;

  @override
  Widget build(BuildContext context) {
    return FormField<Category>(
      validator: (_) => value == null ? 'Elige la categoría.' : null,
      builder: (field) {
        Future<void> choose() async {
          FocusScope.of(context).unfocus();
          final chosen = await showModalBottomSheet<Category>(
            context: context,
            isScrollControlled: true,
            showDragHandle: true,
            useSafeArea: true,
            backgroundColor: Colors.white,
            builder: (context) => _CategoryList(categories),
          );
          if (chosen == null || !field.mounted) return;
          onChanged(chosen);
          field.reset();
        }

        return InkWell(
          key: const Key('product-category'),
          borderRadius: BorderRadius.circular(12),
          onTap: choose,
          child: InputDecorator(
            isEmpty: value == null,
            decoration: InputDecoration(
              hintText: 'Elige la categoría',
              errorText: field.errorText,
              prefixIcon: Icon(value == null ? Icons.sell_outlined : categoryIcon(value!.icon)),
              suffixIcon: const Icon(Icons.expand_more),
            ),
            child: value == null ? null : Text(value!.name, style: const TextStyle(fontSize: 16)),
          ),
        );
      },
    );
  }
}

class _CategoryList extends StatefulWidget {
  const _CategoryList(this.categories);

  final List<Category> categories;

  @override
  State<_CategoryList> createState() => _CategoryListState();
}

class _CategoryListState extends State<_CategoryList> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final needle = normalizeText(_query);
    final visible = [
      for (final c in widget.categories)
        if (normalizeText(c.name).contains(needle)) c,
    ];
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: FractionallySizedBox(
        heightFactor: 0.75,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: TextField(
                onChanged: (text) => setState(() => _query = text),
                decoration: const InputDecoration(
                  hintText: 'Buscar categoría',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
            ),
            Expanded(
              child: visible.isEmpty
                  ? const Center(child: Text('Ninguna categoría coincide'))
                  : ListView.builder(
                      itemCount: visible.length,
                      itemBuilder: (context, i) {
                        final category = visible[i];
                        return ListTile(
                          contentPadding: EdgeInsets.only(
                            left: category.parentId == null ? 20 : 48,
                            right: 20,
                          ),
                          leading: Icon(categoryIcon(category.icon), color: AppColors.navy),
                          title: Text(category.name),
                          onTap: () => Navigator.pop(context, category),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
