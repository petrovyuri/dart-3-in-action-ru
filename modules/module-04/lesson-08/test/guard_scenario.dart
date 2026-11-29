import 'package:swords_and_magic/battle.dart';

void main(List<String> args) {
  fightGuard(
    health: 100,
    strength: 12,
    defense: 5,
    critChance: double.parse(args.single),
  );
}
