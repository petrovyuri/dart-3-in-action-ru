import 'dart:io';
import 'dart:math';

import 'damage.dart';

bool fight(
  Map<String, int> hero,
  String name,
  Map<String, int> stats,
  double critChance,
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
    final command = stdin.readLineSync()?.trim();
    if (command == null) return false;
    if (command == '2') {
      print('Отступление');
      return false;
    }
    if (command != '1' && command != '3') {
      print('Выберите действие от 1 до 3.');
      continue;
    }

    if (command == '3') {
      print('Щит принял удар. Герой не ранен.');
    } else {
      final isCritical = random.nextDouble() < critChance;
      final damage = calculateDamage(
        hero['strength']!,
        stats['armor']!,
        isCritical: isCritical,
      );
      if (isCritical) print('Критический удар!');
      enemyHealth = max(0, enemyHealth - damage);
      print('Удар мечом: $damage. Здоровье противника: $enemyHealth.');
      if (enemyHealth == 0) {
        print('Победа! Проход открыт.');
        return true;
      }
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
