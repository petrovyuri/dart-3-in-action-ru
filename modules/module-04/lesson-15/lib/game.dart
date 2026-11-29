import 'dart:io';

import 'dungeon.dart';
import 'spells.dart';
import 'storage.dart';

void startGame() {
  print('Мечи и Магия 0.0.8+8');
  while (true) {
    _showMenu();
    final input = stdin.readLineSync();
    if (input == null) return;
    final menu = int.tryParse(input.trim(), radix: 10);
    switch (menu) {
      case 1:
        _newGame();
      case 2:
        _resume();
      case 3:
        print('До встречи!');
        return;
      case 4:
        try {
          showScores();
        } on FormatException {
          print('Файл рекордов повреждён.');
        } on FileSystemException {
          print('Не удалось прочитать рекорды.');
        }
      default:
        print('Выберите пункт меню от 1 до 4.');
    }
  }
}

void _showMenu() {
  print('1. Новая игра');
  print('2. Загрузить игру');
  print('3. Выйти');
  print('4. Рекорды');
}

void _newGame() {
  print('Новая игра');
  print('Введите имя главного героя:');
  final inputName = stdin.readLineSync();
  if (inputName == null) return;
  final name = inputName.trim().isEmpty ? 'Герой' : inputName.trim();
  print('Выберите класс: 1. Воин, 2. Паладин, 3. Маг');
  final inputClass = stdin.readLineSync();
  if (inputClass == null) return;
  final heroClass = switch (inputClass.trim()) {
    '1' => 'Воин',
    '2' => 'Паладин',
    '3' => 'Маг',
    _ => '',
  };
  if (heroClass.isEmpty) {
    print('Выберите класс от 1 до 3.');
    return;
  }

  const level = 1;
  final hero = <String, int>{'hp': 100, 'mana': 30, 'strength': 12, 'armor': 5};
  const critChance = 0.1;

  print('--- Лист персонажа ---');
  print('Имя: $name');
  print('Класс: $heroClass');
  print('Уровень: $level');
  print('Здоровье: ${hero['hp']}');
  print('Мана: ${hero['mana']}');
  print('Сила: ${hero['strength']}');
  print('Защита: ${hero['armor']}');
  print('Шанс крита: $critChance');
  print('Жив: ${hero['hp']! > 0}');

  final known = startingSpells(heroClass);
  print(
    known.isEmpty ? 'Заклинаний пока нет.' : 'Заклинания: ${known.join(', ')}.',
  );
  explore(hero, critChance, known, player: name, heroClass: heroClass);
}

void _resume() {
  late final Map<String, dynamic> data;
  try {
    data = loadGame();
  } on PathNotFoundException {
    print('Сохранений пока нет.');
    return;
  } on FormatException {
    print('Файл сохранения повреждён или его версия не поддерживается.');
    return;
  } on FileSystemException {
    print('Не удалось открыть сохранение.');
    return;
  }
  final hero = <String, int>{};
  for (final key in ['hp', 'mana', 'strength', 'armor']) {
    hero[key] = data['hero'][key] as int;
  }
  final known = Set<String>.from(data['spells'] as List);
  print(
    "Возвращается ${data['name']}. Комната ${data['room']}. Мана: ${hero['mana']}.",
  );
  explore(
    hero,
    0.1,
    known,
    player: data['name'],
    heroClass: data['class'],
    room: data['room'],
    waterLeft: data['waterLeft'],
  );
}
