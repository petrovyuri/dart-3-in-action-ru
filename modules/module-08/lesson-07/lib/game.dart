import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'commands.dart';
import 'dungeon.dart';
import 'hero.dart';
import 'journal.dart';
import 'names.dart';
import 'settings.dart';
import 'spells.dart';
import 'storage.dart';

Future<void> startGame(Stream<String> lines) async {
  final commands = StreamIterator<String>(lines);
  try {
    await _runMenu(commands);
  } finally {
    await commands.cancel();
  }
}

Future<void> _runMenu(StreamIterator<String> commands) async {
  print('Мечи и Магия ${Zone.current[#version] ?? gameVersion}');
  print('Режим: ${superMode ? 'SUPER' : 'NORMAL'}.');
  if (gameSeed != null) print('Зерно похода: $gameSeed.');
  while (true) {
    _showMenu();
    final input = await commands.nextLine();
    if (input == null) return;
    final menu = int.tryParse(input.trim(), radix: 10);
    switch (menu) {
      case 1:
        await _newGame(commands);
      case 2:
        await _resume(commands);
      case 3:
        print('До встречи!');
        return;
      case 4:
        try {
          print('Читаем таблицу рекордов…');
          await showScores();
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

Future<void> _newGame(StreamIterator<String> commands) async {
  print('Новая игра');
  print('Введите имя главного героя:');
  final inputName = await commands.nextLine();
  if (inputName == null) return;
  final random = Random(gameSeed);
  final name = heroName(inputName, generate: () => randomName(random));
  print('Выберите класс: 1. Воин, 2. Паладин, 3. Маг');
  final inputClass = await commands.nextLine();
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
  final hero = createHero(heroClass);
  hero.name = name;
  hero.spells.addAll(startingSpells(heroClass));

  print('--- Лист персонажа ---');
  print('Имя: ${hero.name}');
  print('Класс: ${hero.heroClass}');
  print('Уровень: $level');
  print('Здоровье: ${hero.hp}');
  print('Мана: ${hero.mana}');
  print('Сила: ${hero.strength}');
  print('Защита: ${hero.armor}');
  print('Шанс крита: ${Hero.defaultCritChance}');
  print('Жив: ${hero.hp > 0}');

  final known = hero.spells;
  print(
    known.isEmpty ? 'Заклинаний пока нет.' : 'Заклинания: ${known.join(', ')}.',
  );
  await explore(commands, hero, random: random);
}

Future<void> _resume(StreamIterator<String> commands) async {
  late final Map<String, dynamic> data;
  try {
    print('Открываем сохранение…');
    data = await loadGame();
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
  final hero = heroFromSave(data);
  print(
    "Возвращается ${hero.name}. Комната ${data['room']}. Мана: ${hero.mana}.",
  );
  await explore(
    commands,
    hero,
    room: data['room'],
    waterLeft: data['waterLeft'],
    guardName: data['guardName'] as String?,
  );
}
