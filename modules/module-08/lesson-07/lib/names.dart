import 'dart:math';

import 'package:random_name_generator/random_name_generator.dart' as names;

String randomName([Random? random]) =>
    names.RandomNames.seeded(zone: names.Zone.us, random: random).name();

String heroName(String input, {String Function() generate = randomName}) {
  final name = input.trim();
  return name.isEmpty ? generate() : name;
}
