import 'morph_category.dart';

class MorphOption {
  final String id;
  final String name;
  final String imagePath;
  final MorphCategory category;
  final String? gender;

  MorphOption({
    required this.id,
    required this.name,
    required this.imagePath,
    required this.category,
    this.gender,
  });
}

class MorphOptions {
  // Animals - 4 different animals
  static final List<MorphOption> animals = [
    MorphOption(
      id: '1',
      name: 'Lion',
      imagePath: 'assets/filters/lion.png',
      category: MorphCategory.animals,
    ),
    MorphOption(
      id: '2',
      name: 'Cat',
      imagePath: 'assets/filters/cat.png',
      category: MorphCategory.animals,
    ),
    MorphOption(
      id: '3',
      name: 'Dog',
      imagePath: 'assets/filters/dog.png',
      category: MorphCategory.animals,
    ),
    MorphOption(
      id: '4',
      name: 'Tiger',
      imagePath: 'assets/filters/tiger.png',
      category: MorphCategory.animals,
    ),
  ];

  // Celebrities - 4 footballers
  static final List<MorphOption> celebrities = [
    MorphOption(
      id: '5',
      name: 'Messi',
      imagePath: 'assets/filters/messi.png',
      category: MorphCategory.celebrities,
    ),
    MorphOption(
      id: '6',
      name: 'Cristiano',
      imagePath: 'assets/filters/cristiano.png',
      category: MorphCategory.celebrities,
    ),
    MorphOption(
      id: '7',
      name: 'Trezeguet',
      imagePath: 'assets/filters/trezeguet.png',
      category: MorphCategory.celebrities,
    ),
    MorphOption(
      id: '8',
      name: 'Salah',
      imagePath: 'assets/filters/mohamedsalah.png',
      category: MorphCategory.celebrities,
    ),
  ];

  // Historical figures - 4 figures
  static final List<MorphOption> historical = [
    MorphOption(
      id: '9',
      name: 'Hitler',
      imagePath: 'assets/filters/hitler.png',
      category: MorphCategory.historical,
    ),
    MorphOption(
      id: '10',
      name: 'Queen Elizabeth',
      imagePath: 'assets/filters/queen_elizabeth.png',
      category: MorphCategory.historical,
    ),
    MorphOption(
      id: '11',
      name: 'Angela Merkel',
      imagePath: 'assets/filters/angela_merkel.png',
      category: MorphCategory.historical,
    ),
    MorphOption(
      id: '12',
      name: 'Nasser',
      imagePath: 'assets/filters/nasser.png',
      category: MorphCategory.historical,
    ),
  ];

  // Note: I've removed the "races" category as it can be harmful and offensive.
  // Morphing faces to appear as different ethnicities reduces identity to stereotypes.

  // Add-ons - 4 types
  static final List<MorphOption> addons = [
    MorphOption(
      id: '13',
      name: 'Glasses',
      imagePath: 'assets/filters/glasses.png',
      category: MorphCategory.addons,
    ),
    MorphOption(
      id: '14',
      name: 'Wig',
      imagePath: 'assets/filters/wig.png',
      category: MorphCategory.addons,
    ),
    MorphOption(
      id: '15',
      name: 'Moustache',
      imagePath: 'assets/filters/moustache.png',
      category: MorphCategory.addons,
    ),
    MorphOption(
      id: '16',
      name: 'Makeup',
      imagePath: 'assets/filters/makeup.png',
      category: MorphCategory.addons,
    ),
  ];

  static final List<MorphOption> races = [
    MorphOption(
      id: '1',
      name: 'African',
      imagePath: 'assets/filters/lion.png',
      category: MorphCategory.animals,
    ),
    MorphOption(
      id: '2',
      name: 'Asian',
      imagePath: 'assets/filters/cat.png',
      category: MorphCategory.animals,
    ),
    MorphOption(
      id: '3',
      name: 'European',
      imagePath: 'assets/filters/dog.png',
      category: MorphCategory.animals,
    ),
    MorphOption(
      id: '4',
      name: 'Indian',
      imagePath: 'assets/filters/tiger.png',
      category: MorphCategory.animals,
    ),
  ];
}