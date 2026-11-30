import 'package:swords_and_magic/dungeon.dart';
import 'package:swords_and_magic/hero.dart';
import 'package:swords_and_magic/spells.dart';

Future<void> main(List<String> args) async {
  final hero = createHero(args.isEmpty ? 'Воин' : args.single);
  hero.name = 'Мира';
  hero.spells.addAll(startingSpells(hero.heroClass));
  await explore(hero, critChance: 0);
}
