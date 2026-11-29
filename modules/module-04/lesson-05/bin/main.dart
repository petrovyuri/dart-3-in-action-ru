import 'dart:io';
import 'dart:math';

void main(List<String> arguments) {
  // Название и версия игры известны до запуска и не меняются.
  const gameTitle = 'Мечи и Магия';
  const gameVersion = '0.0.4+4';

  // Стартовые характеристики героя тоже известны заранее.
  const startLevel = 1;
  const startHealth = 100;
  const startMana = 30;
  const startStrength = 12;
  const startDefense = 5;
  const startCritChance = 0.1;

  stdout.write(gameTitle);
  stdout.write(' ');
  stdout.writeln(gameVersion);

  showMenu();
  final int menu;
  try {
    menu = int.parse((stdin.readLineSync() ?? '').trim(), radix: 10);
  } on FormatException {
    print('Введите номер пункта меню.');
    return;
  }
  switch (menu) {
    case 1:
      print('Новая игра');
    case 2:
      print('Сохранений пока нет.');
      return;
    case 3:
      print('До встречи!');
      return;
    default:
      print('Выберите пункт меню от 1 до 3.');
      return;
  }

  print('Введите имя главного героя:');
  final inputName = (stdin.readLineSync() ?? '').trim();
  final name = inputName.isEmpty ? 'Герой' : inputName;
  print('Выберите класс: 1. Воин, 2. Паладин, 3. Маг');
  final heroClass = switch ((stdin.readLineSync() ?? '').trim()) {
    '1' => 'Воин',
    '2' => 'Паладин',
    '3' => 'Маг',
    _ => '',
  };
  if (heroClass.isEmpty) {
    print('Выберите класс от 1 до 3.');
    return;
  }

  // Эти значения изменятся в бою и при росте уровня.
  int level = startLevel;
  int health = startHealth;
  int mana = startMana;
  int strength = startStrength;
  int defense = startDefense;
  double critChance = startCritChance;
  bool isAlive = true;

  stdout.writeln('--- Лист персонажа ---');
  stdout.write('Имя: ');
  stdout.writeln(name);
  print('Класс: $heroClass');
  stdout.write('Уровень: ');
  stdout.writeln(level);
  stdout.write('Здоровье: ');
  stdout.writeln(health);
  stdout.write('Мана: ');
  stdout.writeln(mana);
  stdout.write('Сила: ');
  stdout.writeln(strength);
  stdout.write('Защита: ');
  stdout.writeln(defense);
  stdout.write('Шанс крита: ');
  stdout.writeln(critChance);
  stdout.write('Жив: ');
  stdout.writeln(isAlive);

  print('Каменный страж преграждает путь.');
  print('1. Ударить мечом');
  print('2. Отступить');
  final command = (stdin.readLineSync() ?? '').trim();
  switch (command) {
    case '1':
      print('Удар мечом');
      const guardHealth = 20;
      const guardDefense = 5;
      final isCritical = Random().nextDouble() < critChance;
      final damage = calculateDamage(
        strength,
        guardDefense,
        isCritical: isCritical,
      );
      if (isCritical) {
        print('Критический удар!');
      }
      final remainingHealth = max(0, guardHealth - damage);
      print('Урон: $damage');
      print('Здоровье стража: $remainingHealth');
      print('Страж жив: ${remainingHealth > 0}');
    case '2':
      print('Отступление');
    default:
      print('Неизвестное действие');
  }
}

void showMenu() {
  print('1. Новая игра');
  print('2. Загрузить игру');
  print('3. Выйти');
}

int calculateDamage(int strength, int defense, {bool isCritical = false}) {
  final damage = max(0, strength - defense);
  return isCritical ? damage * 2 : damage;
}
