import 'dart:io';
import 'dart:math';

import 'damage.dart';
import 'spells.dart';

bool fight(
  Map<String, int> hero,
  String name,
  Map<String, int> stats,
  double critChance,
  Set<String> known,
) {
  var enemyHealth = stats['hp']!;
  final random = Random();
  var heavy = false;
  var turn = 1;

  while (true) {
    print(
      'Ход $turn. Здоровье героя: ${hero['hp']}. Здоровье противника: $enemyHealth.',
    );
    print(
      heavy
          ? '$name замахивается для тяжёлого удара!'
          : '$name готовит обычный удар.',
    );
    print('1. Ударить мечом');
    print('2. Отступить');
    print('3. Прикрыться щитом');
    if (known.isNotEmpty) print('4. Заклинание (мана: ${hero['mana']})');

    final command = stdin.readLineSync()?.trim();
    if (command == null) return false;
    var skipReply = false;
    switch (command) {
      case '1':
        final critical = random.nextDouble() < critChance;
        final damage = calculateDamage(
          hero['strength']!,
          stats['armor']!,
          isCritical: critical,
        );
        if (critical) print('Критический удар!');
        enemyHealth = max(0, enemyHealth - damage);
        print('Удар мечом: $damage. Здоровье противника: $enemyHealth.');
      case '2':
        print('Отступление');
        return false;
      case '3':
        skipReply = true;
        print('Щит принял удар. Герой не ранен.');
      case '4':
        if (known.isEmpty) {
          print('Герой пока не знает заклинаний.');
          continue;
        }
        for (final spell in known) {
          print('$spell: ${manaCost[spell]} маны, ${describeSpell(spell)}.');
        }
        print('Введите название или 0, чтобы вернуться.');
        final spell = stdin.readLineSync()?.trim();
        if (spell == null) return false;
        if (spell == '0') continue;
        if (!canCast(known, spell, hero['mana']!)) {
          print(
            known.contains(spell)
                ? 'Не хватает маны.'
                : 'Герой не знает такого заклинания.',
          );
          continue;
        }
        final heals = spell == 'Skyflare' || spell == 'Sunweave';
        if (heals && hero['hp'] == 100) {
          print('Здоровье уже полное.');
          continue;
        }
        hero['mana'] = hero['mana']! - manaCost[spell]!;
        print('$spell! Осталось маны: ${hero['mana']}.');
        if (heals) {
          hero['hp'] = min(100, hero['hp']! + 20);
          print('После лечения здоровье: ${hero['hp']}.');
        } else {
          enemyHealth = max(0, enemyHealth - spellDamage[spell]!);
          print('Здоровье противника: $enemyHealth.');
          skipReply = spell == 'Tendrilex';
          if (skipReply && enemyHealth > 0) {
            print('Корни сковали противника. Ответного удара нет.');
          }
        }
      default:
        print('Выберите действие из меню.');
        continue;
    }
    if (enemyHealth == 0) {
      print('Победа! Проход открыт.');
      return true;
    }
    if (!skipReply) {
      final reply = calculateDamage(
        stats[heavy ? 'heavy' : 'hit']!,
        hero['armor']!,
      );
      hero['hp'] = max(0, hero['hp']! - reply);
      print('$name наносит $reply урона. Здоровье героя: ${hero['hp']}.');
      if (hero['hp'] == 0) {
        print('Герой пал в бою.');
        return false;
      }
    }
    heavy = !heavy;
    turn++;
  }
}
