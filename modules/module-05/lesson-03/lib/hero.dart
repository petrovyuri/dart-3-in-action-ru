import 'dart:math';

class Hero {
  static const int maxHp = 100;
  static const int maxMana = 50;
  static const double defaultCritChance = 0.1;

  String name = 'Герой';
  String heroClass = 'Воин';
  int hp = maxHp;
  int mana = 30;
  int strength = 12;
  int armor = 5;
  final Set<String> spells = {};

  void takeDamage(int amount) {
    hp = max(0, hp - amount);
  }

  void heal(int amount) {
    hp = min(maxHp, hp + amount);
  }

  void restoreMana(int amount) {
    mana = min(maxMana, mana + amount);
  }

  Map<String, int> statsForSave() {
    return {'hp': hp, 'mana': mana, 'strength': strength, 'armor': armor};
  }
}
