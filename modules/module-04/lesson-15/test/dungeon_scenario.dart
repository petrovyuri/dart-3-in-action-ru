import 'package:swords_and_magic/dungeon.dart';

import 'package:swords_and_magic/spells.dart';

void main(List<String> args) {
  final hero = {'hp': 100, 'mana': 30, 'strength': 12, 'armor': 5};
  final heroClass = args.isEmpty ? 'Воин' : args.single;
  explore(
    hero,
    0.0,
    startingSpells(heroClass),
    player: 'Мира',
    heroClass: heroClass,
  );
}
