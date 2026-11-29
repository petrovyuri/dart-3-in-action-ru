import 'dart:io';
import 'dart:math';

import 'battle.dart';
import 'monsters.dart';
import 'storage.dart';

void explore(
  Map<String, int> hero,
  double critChance,
  Set<String> known, {
  required String player,
  required String heroClass,
  int room = 1,
  bool waterLeft = true,
}) {
  const route = ['Пещерный волк', 'Каменный страж', 'Железный паук'];
  for (var i = room - 1; i < route.length; i++) {
    final name = route[i];
    print('В комнате вас ждёт: $name.');
    if (!fight(hero, name, monsters[name]!, critChance, known)) return;
    if (i == route.length - 1) break;
    if (i == 0) {
      if (known.isNotEmpty) {
        if (known.add('Tendrilex')) {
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
      final choice = _visitSpring(hero);
      if (choice == null) return;
      waterLeft = !choice;
    }
    try {
      writeJson(savePath, {
        'version': 1,
        'name': player,
        'class': heroClass,
        'room': i + 2,
        'hero': hero,
        'spells': known.toList(),
        'waterLeft': waterLeft,
      });
      print('Игра сохранена перед комнатой ${i + 2}.');
    } on FileSystemException {
      print('Не удалось записать сохранение. Поход продолжается.');
    }
  }
  try {
    recordWin(player, hero['hp']!);
  } on FormatException {
    print('Файл рекордов повреждён. Результат не записан.');
  } on FileSystemException {
    print('Не удалось сохранить рекорд.');
  }
  print('Подземелье пройдено! Здоровье: ${hero['hp']}. Мана: ${hero['mana']}.');
}

// Возвращает true, если герой выпил воду, и null при конце ввода.
bool? _visitSpring(Map<String, int> hero) {
  print('У источника. Здоровье: ${hero['hp']}/100. Мана: ${hero['mana']}/50.');
  while (true) {
    print(
      '1. Восстановить 20 здоровья  2. Восстановить 20 маны  3. Оставить воду',
    );
    final command = stdin.readLineSync()?.trim();
    switch (command) {
      case null:
        return null;
      case '1':
        hero['hp'] = min(100, hero['hp']! + 20);
        print('Здоровье: ${hero['hp']}. Источник иссяк.');
        return true;
      case '2':
        hero['mana'] = min(50, hero['mana']! + 20);
        print('Мана: ${hero['mana']}. Источник иссяк.');
        return true;
      case '3':
        return false;
      default:
        print('Выберите пункт от 1 до 3.');
    }
  }
}
