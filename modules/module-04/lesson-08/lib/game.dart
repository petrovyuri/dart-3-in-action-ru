import 'dart:io';

import 'battle.dart';

void startGame() {
  print('Мечи и Магия 0.0.5+5');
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
  const health = 100;
  const mana = 30;
  const strength = 12;
  const defense = 5;
  const critChance = 0.1;

  print('--- Лист персонажа ---');
  print('Имя: $name');
  print('Класс: $heroClass');
  print('Уровень: $level');
  print('Здоровье: $health');
  print('Мана: $mana');
  print('Сила: $strength');
  print('Защита: $defense');
  print('Шанс крита: $critChance');
  print('Жив: ${health > 0}');

  fightGuard(
    health: health,
    strength: strength,
    defense: defense,
    critChance: critChance,
  );
}
