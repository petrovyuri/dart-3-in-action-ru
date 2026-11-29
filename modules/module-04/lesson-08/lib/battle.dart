import 'dart:io';
import 'dart:math';

import 'damage.dart';

void fightGuard({
  required int health,
  required int strength,
  required int defense,
  required double critChance,
}) {
  var guardHealth = 20;
  const guardDefense = 5;
  final random = Random();
  var heavy = false;
  var turn = 1;
  print('Каменный страж преграждает путь.');

  while (health > 0 && guardHealth > 0) {
    print('Ход $turn. Здоровье героя: $health. Здоровье стража: $guardHealth.');
    print(
      heavy
          ? 'Страж замахивается для тяжёлого удара!'
          : 'Страж готовит обычный удар.',
    );
    print('1. Ударить мечом');
    print('2. Отступить');
    print('3. Прикрыться щитом');
    final command = stdin.readLineSync()?.trim();
    if (command == null) return;
    if (command == '2') {
      print('Отступление');
      return;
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
        strength,
        guardDefense,
        isCritical: isCritical,
      );
      if (isCritical) print('Критический удар!');
      guardHealth = max(0, guardHealth - damage);
      print('Удар мечом: $damage. Здоровье стража: $guardHealth.');
      if (guardHealth == 0) {
        print('Страж повержен. Проход открыт!');
        return;
      }
      final reply = calculateDamage(heavy ? 105 : 15, defense);
      health = max(0, health - reply);
      print('Страж наносит $reply урона. Здоровье героя: $health.');
      if (health == 0) {
        print('Герой пал в бою.');
        return;
      }
    }
    heavy = !heavy;
    turn++;
  }
}
