import 'package:swords_and_magic/dungeon.dart';
import 'package:swords_and_magic/hero.dart';
import 'package:swords_and_magic/spells.dart';

void main(List<String> args) {
  final hero = Hero();
  hero.name = 'Мира';
  hero.heroClass = args.isEmpty ? 'Воин' : args.single;
  hero.spells.addAll(startingSpells(hero.heroClass));
  explore(hero, critChance: 0);
}
