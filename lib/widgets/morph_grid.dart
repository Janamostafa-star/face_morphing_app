import 'package:flutter/material.dart';
import '../models/morph_category.dart';
import '../models/morph_option.dart';

class MorphGrid extends StatelessWidget {
  final MorphCategory category;
  final MorphOption? selectedMorph;
  final Function(MorphOption) onMorphSelected;

  const MorphGrid({
    required this.category,
    required this.selectedMorph,
    required this.onMorphSelected,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final morphs = _getMorphsForCategory(category);

    return Container(
      height: 100,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: morphs.length,
        itemBuilder: (context, index) {
          final morph = morphs[index];
          final isSelected = selectedMorph?.id == morph.id;

          return GestureDetector(
            onTap: () => onMorphSelected(morph),
            child: Container(
              width: 80,
              margin: const EdgeInsets.only(right: 10),
              decoration: BoxDecoration(
                color: isSelected ? Colors.blue : Colors.white24,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected ? Colors.blue : Colors.white54,
                  width: 2,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Try to show the actual image, fallback to icon
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      morph.imagePath,
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.face,
                          color: Colors.white,
                          size: 40,
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    morph.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  List<MorphOption> _getMorphsForCategory(MorphCategory category) {
    switch (category) {
      case MorphCategory.animals:
        return MorphOptions.animals;
      case MorphCategory.celebrities:
        return MorphOptions.celebrities;
      case MorphCategory.historical:
        return MorphOptions.historical;
      case MorphCategory.addons:
        return MorphOptions.addons;
      default:
        return [];
    }
  }
}