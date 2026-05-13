enum MorphCategory {
  animals,
  celebrities,
  historical,
  races,
  addons,
}

extension MorphCategoryExtension on MorphCategory {
  String get name {
    switch (this) {
      case MorphCategory.animals:
        return 'Animals';
      case MorphCategory.celebrities:
        return 'Celebrities';
      case MorphCategory.historical:
        return 'Historical';
      case MorphCategory.races:
        return 'Races';
      case MorphCategory.addons:
        return 'Add-ons';
    }
  }

  String get icon {
    switch (this) {
      case MorphCategory.animals:
        return '🐾';
      case MorphCategory.celebrities:
        return '⭐';
      case MorphCategory.historical:
        return '📜';
      case MorphCategory.races:
        return '🌍';
      case MorphCategory.addons:
        return '🎭';
    }
  }
}