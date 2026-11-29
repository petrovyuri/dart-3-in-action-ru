import 'dart:io';

import 'dungeon.dart';
import 'spells.dart';

void startGame() {
  print('Мечи и Магия 0.0.7+7');
  while (true) {
    _showMenu();
    final input = stdin.readLineSync();
    if (input == null) return;
    final menu = int.tryParse(input.trim(), radix: 10);
    switch (menu) {
      case 1:
        _newGame();
      case 2:
        print('Сохранений пока нет.');
      case 3:
        print('До встречи!');
        return;
      default:
        print('Выберите пункт меню от 1 до 3.');
    }
  }
}

void _showMenu() {
  print('1. Новая игра');
  print('2. Загрузить игру');
  print('3. Выйти');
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
  explore(hero, critChance, known);
}
