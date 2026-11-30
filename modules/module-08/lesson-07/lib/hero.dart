import 'dart:math';

import 'damage.dart';
import 'settings.dart';
import 'spells.dart';

class BattleMove {
  final int damage;
  final String? blockMessage;

  const BattleMove(this.damage, {this.blockMessage});
}

mixin Healing {
  int get hp;
  set hp(int value);
  int get healthLimit;

  void heal(int amount) {
    hp = min(healthLimit, hp + amount);
  }
}

abstract class Hero with Healing {
  @override
  int get healthLimit => maxHp;

  static const int maxHp = 100;
  static const int maxMana = 50;
  static const double defaultCritChance = 0.1;

  String name = 'Герой';
  String get heroClass;
  String get actionName;
  BattleMove? useAction(int enemyArmor, bool heavy);
  @override
  int hp = maxHp;
  int mana = 30;
  int strength = 12;
  int armor = 5;
  final Set<String> spells = {};

  void takeDamage(int amount) {
    if (superMode) return;
    hp = max(0, hp - amount);
  }

  void restoreMana(int amount) {
    mana = min(maxMana, mana + amount);
  }

  BattleMove? castSpell(String spell) {
    if (!canCast(spells, spell, mana)) {
      print(
        spells.contains(spell)
            ? 'Не хватает маны.'
            : 'Герой не знает такого заклинания.',
      );
      return null;
    }
    final heals = spell == 'Skyflare' || spell == 'Sunweave';
    if (heals && hp == maxHp) {
      print('Здоровье уже полное.');
      return null;
    }
    mana -= manaCost[spell]!;
    print('$spell! Осталось маны: $mana.');
    if (heals) {
      heal(20);
      print('После лечения здоровье: $hp.');
      return const BattleMove(0);
    }
    return BattleMove(
      spellDamage[spell]!,
      blockMessage: spell == 'Tendrilex'
          ? 'Корни сковали противника. Ответного удара нет.'
          : null,
    );
  }

  Map<String, int> statsForSave() {
    return {'hp': hp, 'mana': mana, 'strength': strength, 'armor': armor};
  }
}

class Warrior extends Hero {
  @override
  String get heroClass => 'Воин';
  @override
  String get actionName => 'Контратака на тяжёлый удар';

  @override
  BattleMove? useAction(int enemyArmor, bool heavy) {
    if (!heavy) {
      print('Для контратаки дождитесь тяжёлого замаха.');
      return null;
    }
    final damage = calculateDamage(strength + 4, enemyArmor);
    print('Контратака: $damage урона.');
    return BattleMove(damage, blockMessage: 'Щит остановил тяжёлый удар.');
  }
}

class Mage extends Hero {
  @override
  String get heroClass => 'Маг';
  @override
  String get actionName => 'Связать корнями (Tendrilex, 15 маны)';

  @override
  BattleMove? useAction(int enemyArmor, bool heavy) => castSpell('Tendrilex');
}

class Paladin extends Hero {
  @override
  String get heroClass => 'Паладин';
  @override
  String get actionName => 'Исцелиться (Skyflare, 10 маны)';

  @override
  BattleMove? useAction(int enemyArmor, bool heavy) => castSpell('Skyflare');
}

Hero createHero(String heroClass) {
  return switch (heroClass) {
    'Воин' => Warrior(),
    'Маг' => Mage(),
    'Паладин' => Paladin(),
    _ => throw const FormatException('Неизвестный класс героя'),
  };
}
