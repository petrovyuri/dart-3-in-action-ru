import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'battle.dart';
import 'commands.dart';
import 'hero.dart';
import 'monsters.dart';
import 'names.dart';
import 'storage.dart';
import 'settings.dart';

Future<void> explore(
  StreamIterator<String> commands,
  Hero hero, {
  double critChance = Hero.defaultCritChance,
  int room = 1,
  bool waterLeft = true,
  String? guardName,
  Random? random,
}) async {
  final rolls = random ?? Random(gameSeed);
  const route = ['Пещерный волк', 'Каменный страж', 'Железный паук'];
  for (var i = room - 1; i < route.length; i++) {
    final name = route[i];
    print('В комнате вас ждёт: $name.');
    if (i == 1) {
      guardName ??= randomName(rolls);
      print('На щите стража выгравировано имя: $guardName.');
    }
    if (!await fight(
      commands,
      hero,
      name,
      monsters[name]!,
      critChance,
      rolls,
    )) {
      return;
    }
    if (i == route.length - 1) break;
    if (i == 0) {
      if (hero.spells.isNotEmpty) {
        if (hero.spells.add('Tendrilex')) {
          print('На свитке начертано Tendrilex. Вы выучили заклинание.');
        } else {
          print('Вы уже знаете заклинание со свитка: Tendrilex.');
        }
      }
      print('На следующей двери вмятины от молота.');
    } else {
      print('Из-за следующей двери доносится скрежет железных лап.');
    }
    if (waterLeft) {
      final choice = await _visitSpring(commands, hero);
      if (choice == null) return;
      waterLeft = !choice;
    }
    if (i == 0) guardName = randomName(rolls);
    try {
      writeJson(savePath, {
        'version': 1,
        'name': hero.name,
        'guardName': guardName,
        'class': hero.heroClass,
        'room': i + 2,
        'hero': hero.statsForSave(),
        'spells': hero.spells.toList(),
        'waterLeft': waterLeft,
      });
      print('Игра сохранена перед комнатой ${i + 2}.');
    } on FileSystemException {
      print('Не удалось записать сохранение. Поход продолжается.');
    }
  }
  try {
    await recordWin(hero.name, hero.hp);
  } on FormatException {
    print('Файл рекордов повреждён. Результат не записан.');
  } on FileSystemException {
    print('Не удалось сохранить рекорд.');
  }
  print('Подземелье пройдено! Здоровье: ${hero.hp}. Мана: ${hero.mana}.');
}

// Возвращает true, если герой выпил воду, и null при конце ввода.
Future<bool?> _visitSpring(StreamIterator<String> commands, Hero hero) async {
  print(
    'У источника. Здоровье: ${hero.hp}/${Hero.maxHp}. Мана: ${hero.mana}/${Hero.maxMana}.',
  );
  while (true) {
    print(
      '1. Восстановить 20 здоровья  2. Восстановить 20 маны  3. Оставить воду',
    );
    final command = (await commands.nextLine())?.trim();
    switch (command) {
      case null:
        return null;
      case '1':
        hero.heal(20);
        print('Здоровье: ${hero.hp}. Источник иссяк.');
        return true;
      case '2':
        hero.restoreMana(20);
        print('Мана: ${hero.mana}. Источник иссяк.');
        return true;
      case '3':
        return false;
      default:
        print('Выберите пункт от 1 до 3.');
    }
  }
}
