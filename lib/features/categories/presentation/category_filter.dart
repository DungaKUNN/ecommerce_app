import 'package:flutter/material.dart';
import '../data/category_service.dart';

class CategoryFilter extends StatefulWidget {
  final void Function(int?) onSelected;

  const CategoryFilter({super.key, required this.onSelected});

  @override
  State<CategoryFilter> createState() => _CategoryFilterState();
}

class _CategoryFilterState extends State<CategoryFilter> {
  List categories = [];
  int? selectedId;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    categories = await CategoryService.getCategories();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: categories.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          if (i == 0) {
            return _item(
              label: "Todos",
              selected: selectedId == null,
              onTap: () {
                setState(() => selectedId = null);
                widget.onSelected(null);
              },
            );
          }

          final cat = categories[i - 1];

          return _item(
            label: cat["name"],
            selected: selectedId == cat["id"],
            onTap: () {
              setState(() => selectedId = cat["id"]);
              widget.onSelected(cat["id"]);
            },
          );
        },
      ),
    );
  }

  Widget _item({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color:
              selected
                  ? Theme.of(context).colorScheme.primary
                  : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
