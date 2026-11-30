import 'package:random_name_generator/random_name_generator.dart' as names;

String randomName() => names.RandomNames(names.Zone.us).name();

String heroName(String input, {String Function() generate = randomName}) {
  final name = input.trim();
  return name.isEmpty ? generate() : name;
}
