import 'package:doc_book/models/category.dart';
import 'package:flutter/material.dart';

class CategoryCard extends StatefulWidget {
  final CategoryModel category;
  final bool isSelected;
  final VoidCallback onTap;

  const CategoryCard({
    super.key,
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<CategoryCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;

    return AnimatedScale(
      scale: _isPressed ? 0.95 : 1.0,
      duration: const Duration(milliseconds: 100),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapCancel: () => setState(() => _isPressed = false),
          onTapUp: (_) => setState(() => _isPressed = false),
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: widget.isSelected ? primaryColor : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: widget.isSelected
                    ? primaryColor
                    : Colors.grey.shade200,
                width: 1.2,
              ),
              boxShadow: widget.isSelected
                  ? [
                      BoxShadow(
                        color: primaryColor.withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 📌 Icon Container
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: widget.isSelected
                        ? Colors.white.withOpacity(0.2)
                        : primaryColor.withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _getCategoryIcon(widget.category.name),
                    size: 18,
                    color: widget.isSelected ? Colors.white : primaryColor,
                  ),
                ),
                const SizedBox(width: 10),

                // 📌 Category Title
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 250),
                  style: TextStyle(
                    fontFamily: theme.textTheme.bodyMedium?.fontFamily,
                    fontWeight: widget.isSelected ? FontWeight.bold : FontWeight.w500,
                    fontSize: 13.5,
                    color: widget.isSelected
                        ? Colors.white
                        : Colors.grey.shade800,
                    letterSpacing: 0.2,
                  ),
                  child: Text(widget.category.name),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 💡 Helper សម្រាប់ជ្រើសរើស Icon ស្វ័យប្រវត្តិតាមឈ្មោះ Category
  IconData _getCategoryIcon(String name) {
    final lowerName = name.toLowerCase();
    if (lowerName.contains('cardio') || lowerName.contains('heart')) {
      return Icons.favorite_rounded;
    } else if (lowerName.contains('dent') || lowerName.contains('tooth')) {
      return Icons.clean_hands_rounded;
    } else if (lowerName.contains('eye') || lowerName.contains('vision')) {
      return Icons.remove_red_eye_rounded;
    } else if (lowerName.contains('brain') || lowerName.contains('neuro')) {
      return Icons.psychology_rounded;
    } else if (lowerName.contains('child') || lowerName.contains('pedia')) {
      return Icons.child_care_rounded;
    }
    return Icons.medical_services_rounded; // Default Icon
  }
}