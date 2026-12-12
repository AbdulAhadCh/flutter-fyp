import 'dart:math';

import '../models/story.dart';

class SimTraitValues {
  const SimTraitValues._();

  static const List<LocalText> shirts = [
    LocalText('green checked shirt', 'سبز چیک والی قمیض'),
    LocalText('light blue shirt', 'ہلکی نیلی قمیض'),
    LocalText('maroon shirt', 'میرون قمیض'),
  ];

  static const List<LocalText> headwear = [
    LocalText('sunglasses', 'دھوپ کا چشمہ'),
    LocalText('grey cap', 'سرمئی ٹوپی'),
    LocalText('no hat, round glasses', 'گول عینک'),
  ];

  static const List<LocalText> carColours = [
    LocalText('silver', 'چاندی رنگ'),
    LocalText('white', 'سفید'),
    LocalText('dark blue', 'گہرا نیلا'),
  ];

  static const List<LocalText> carMarks = [
    LocalText(
      'a yellow sticker on the back window',
      'پچھلی کھڑکی پر پیلا اسٹیکر',
    ),
    LocalText('a dent on the front door', 'آگے کے دروازے پر ڈینٹ'),
    LocalText('a tissue box on the dashboard', 'ڈیش بورڈ پر ٹشو باکس'),
  ];

  static const LocalText held = LocalText(
    'always car keys',
    'ہمیشہ گاڑی کی چابیاں',
  );
}

class SimTraits {
  const SimTraits({
    required this.seed,
    required this.shirt,
    required this.headwear,
    required this.carColour,
    required this.carMark,
    required this.held,
  });

  factory SimTraits.fromSeed(int seed) {
    final random = Random(seed);
    return SimTraits(
      seed: seed,
      shirt:
          SimTraitValues.shirts[random.nextInt(SimTraitValues.shirts.length)],
      headwear: SimTraitValues
          .headwear[random.nextInt(SimTraitValues.headwear.length)],
      carColour: SimTraitValues
          .carColours[random.nextInt(SimTraitValues.carColours.length)],
      carMark: SimTraitValues
          .carMarks[random.nextInt(SimTraitValues.carMarks.length)],
      held: SimTraitValues.held,
    );
  }

  factory SimTraits.randomSeed({int? seed}) {
    final selectedSeed = seed ?? DateTime.now().millisecondsSinceEpoch;
    return SimTraits.fromSeed(selectedSeed);
  }

  factory SimTraits.seeded(int seed) => SimTraits.fromSeed(seed);

  static SimTraits pick(int seed) => SimTraits.fromSeed(seed);

  final int seed;
  final LocalText shirt;
  final LocalText headwear;
  final LocalText carColour;
  final LocalText carMark;
  final LocalText held;

  Map<String, dynamic> toJson() {
    return {
      'seed': seed,
      'shirt': {'en': shirt.en, 'ur': shirt.ur},
      'headwear': {'en': headwear.en, 'ur': headwear.ur},
      'carColour': {'en': carColour.en, 'ur': carColour.ur},
      'carMark': {'en': carMark.en, 'ur': carMark.ur},
      'held': {'en': held.en, 'ur': held.ur},
    };
  }

  factory SimTraits.fromJson(Map<String, dynamic> json) {
    final seed = json['seed'] is int
        ? json['seed'] as int
        : DateTime.now().millisecondsSinceEpoch;
    final generated = SimTraits.fromSeed(seed);

    LocalText readLocalText(String key) {
      final value = json[key];
      if (value is Map) {
        return LocalText(
          value['en']?.toString() ?? '',
          value['ur']?.toString() ?? '',
        );
      }
      return generated.held;
    }

    return SimTraits(
      seed: seed,
      shirt: json.containsKey('shirt')
          ? readLocalText('shirt')
          : generated.shirt,
      headwear: json.containsKey('headwear')
          ? readLocalText('headwear')
          : generated.headwear,
      carColour: json.containsKey('carColour')
          ? readLocalText('carColour')
          : generated.carColour,
      carMark: json.containsKey('carMark')
          ? readLocalText('carMark')
          : generated.carMark,
      held: json.containsKey('held') ? readLocalText('held') : generated.held,
    );
  }
}
