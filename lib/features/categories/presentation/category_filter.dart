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
    final data = await CategoryService.getCategories();
    categories = data.map<Map<String, dynamic>>((cat) {
      final rawId = cat["id"];
      final id = rawId is int ? rawId : int.tryParse(rawId.toString());
      return {
        ...cat,
        "id": id,
      };
    }).toList();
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
              icon: Icons.grid_view_rounded,
              color: Theme.of(context).colorScheme.primary,
              selected: selectedId == null,
              onTap: () {
                setState(() => selectedId = null);
                widget.onSelected(null);
              },
            );
          }

          final cat = categories[i - 1];
          final label = cat["name"].toString();
          final color = _categoryColor(label, Theme.of(context).colorScheme);

          return _item(
            label: label,
            icon: _categoryIcon(label),
            color: color,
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
    required IconData icon,
    required Color color,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.15) : Colors.grey.shade100,
          border: Border.all(
            color: selected ? color : Colors.grey.shade300,
          ),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? color : Colors.grey.shade700,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: selected ? color : Colors.black87,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _categoryColor(String label, ColorScheme scheme) {
    final name = label.toLowerCase();

    if (name.contains("ropa") || name.contains("moda")) {
      return const Color(0xFFB44C4C);
    }

    if (name.contains("tecn") || name.contains("electron")) {
      return const Color(0xFF2F6FB0);
    }

    if (name.contains("hogar") || name.contains("casa")) {
      return const Color(0xFF2C8C6A);
    }

    if (name.contains("belleza") || name.contains("salud")) {
      return const Color(0xFF8C4BAF);
    }

    if (name.contains("deporte") || name.contains("fitness")) {
      return const Color(0xFFB8792A);
    }

    return scheme.primary;
  }

  IconData _categoryIcon(String label) {
    final name = label.toLowerCase();

    if (name.contains("ropa") || name.contains("moda")) {
      return Icons.checkroom_rounded;
    }

    if (name.contains("tecn") || name.contains("electron")) {
      return Icons.headphones_rounded;
    }

    if (name.contains("hogar") || name.contains("casa")) {
      return Icons.chair_alt_rounded;
    }

    if (name.contains("belleza") || name.contains("salud")) {
      return Icons.spa_rounded;
    }

    if (name.contains("deporte") || name.contains("fitness")) {
      return Icons.sports_soccer_rounded;
    }

    return Icons.category_rounded;
  }
}
