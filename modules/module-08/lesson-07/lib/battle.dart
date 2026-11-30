import 'dart:async';
import 'dart:math';

import 'battle_action.dart';
import 'commands.dart';
import 'damage.dart';
import 'hero.dart';
import 'spells.dart';
import 'settings.dart';

Future<bool> fight(
  StreamIterator<String> commands,
  Hero hero,
  String name,
  Map<String, int> stats,
  double critChance,
  Random random,
) async {
  final known = hero.spells;
  var enemyHealth = stats['hp']!;
  var heavy = false;
  var turn = 1;

  while (true) {
    print(
      'Ход $turn. Здоровье героя: ${hero.hp}. Здоровье противника: $enemyHealth.',
    );
    print(
      heavy
          ? '$name замахивается для тяжёлого удара!'
          : '$name готовит обычный удар.',
    );
    print('1. Ударить мечом');
    print('2. Отступить');
    print('3. Прикрыться щитом');
    if (known.isNotEmpty) print('4. Заклинание (мана: ${hero.mana})');

    print('5. ${hero.actionName}');
    final words = [
      'удар',
      'отступить',
      'щит',
      if (known.isNotEmpty) 'книга',
      'приём',
    ];
    print('Введите номер или слово: ${words.join(', ')}.');

    final command = await commands.nextLine();
    if (command == null) return false;
    var skipReply = false;
    BattleMove? move;
    switch (command.toBattleAction()) {
      case Strike():
        final critical = random.nextDouble() < critChance;
        final damage = calculateDamage(
          hero.strength,
          stats['armor']!,
          isCritical: critical,
        );
        if (critical) print('Критический удар!');
        enemyHealth = max(0, enemyHealth - damage);
        print('Удар мечом: $damage. Здоровье противника: $enemyHealth.');
      case Retreat():
        print('Отступление');
        return false;
      case Guard():
        skipReply = true;
        print('Щит принял удар. Герой не ранен.');
      case Spellbook():
        if (known.isEmpty) {
          print('Герой пока не знает заклинаний.');
          continue;
        }
        for (final spell in known) {
          print('$spell: ${manaCost[spell]} маны, ${describeSpell(spell)}.');
        }
        print('Введите название или 0, чтобы вернуться.');
        final spell = (await commands.nextLine())?.trim();
        if (spell == null) return false;
        if (spell == '0') continue;
        move = hero.castSpell(spell);
        if (move == null) continue;
      case Special():
        move = hero.useAction(stats['armor']!, heavy);
        if (move == null) continue;
      case UnknownAction():
        print('Выберите действие из меню.');
        continue;
    }
    if (move != null) {
      if (move.damage > 0) {
        enemyHealth = max(0, enemyHealth - move.damage);
        print('Здоровье противника: $enemyHealth.');
      }
      if (move.blockMessage != null && enemyHealth > 0) {
        skipReply = true;
        print(move.blockMessage);
      }
    }
    if (enemyHealth == 0) {
      print('Победа! Проход открыт.');
      return true;
    }
    if (!skipReply) {
      print('$name готовится ответить…');
      await Future<void>.delayed(const Duration(milliseconds: 350));
      final reply = calculateDamage(
        stats[heavy ? 'heavy' : 'hit']!,
        hero.armor,
      );
      hero.takeDamage(reply);
      if (superMode) {
        print('Режим SUPER поглотил удар. Здоровье героя: ${hero.hp}.');
      } else {
        print('$name наносит $reply урона. Здоровье героя: ${hero.hp}.');
      }
      if (hero.hp == 0) {
        print('Герой пал в бою.');
        return false;
      }
    }
    heavy = !heavy;
    turn++;
  }
}
