import 'dart:async';
import 'dart:io';

import 'package:swords_and_magic/commands.dart';
import 'package:swords_and_magic/dungeon.dart';
import 'package:swords_and_magic/hero.dart';
import 'package:swords_and_magic/spells.dart';

Future<void> main(List<String> args) async {
  final hero = createHero(args.isEmpty ? 'Воин' : args.single);
  hero.name = 'Мира';
  hero.spells.addAll(startingSpells(hero.heroClass));
  final commands = StreamIterator<String>(commandLines(stdin));
  try {
    await explore(commands, hero, critChance: 0);
  } finally {
    await commands.cancel();
  }
}
