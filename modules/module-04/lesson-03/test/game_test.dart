import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

Future<List<String>> play(List<String> input) async {
  final process = await Process.start(Platform.resolvedExecutable, [
    'bin/main.dart',
  ]);
  final output = process.stdout.transform(utf8.decoder).join();
  final errors = process.stderr.transform(utf8.decoder).join();
  for (final line in input) {
    process.stdin.writeln(line);
  }
  await process.stdin.close();
  expect(await process.exitCode, 0, reason: await errors);
  return const LineSplitter().convert(await output);
}

void main() {
  test('воин ударил с силой из листа персонажа', () async {
    final lines = await play(['1', '  Mira  ', '1', '1']);
    expect(lines, containsAll(['Имя: Mira', 'Класс: Воин', 'Сила: 12']));
    expect(lines.sublist(lines.length - 4), [
      'Удар мечом',
      'Урон: 7',
      'Здоровье стража: 13',
      'Страж жив: true',
    ]);
  });

  test('маг отступил без удара', () async {
    final lines = await play(['1', '   ', '3', ' 2 ']);
    expect(lines, containsAll(['Имя: Герой', 'Класс: Маг']));
    expect(lines.last, 'Отступление');
    expect(lines.any((line) => line.startsWith('Урон:')), isFalse);
  });

  test('неизвестное действие паладина завершает ход', () async {
    final lines = await play(['1', 'Mira', '2', '01']);
    expect(lines, contains('Класс: Паладин'));
    expect(lines.last, 'Неизвестное действие');
  });

  test('загрузка, выход и ошибки останавливают игру до боя', () async {
    for (final entry in <List<String>, String>{
      ['2']: 'Сохранений пока нет.',
      ['3']: 'До встречи!',
      ['4']: 'Выберите пункт меню от 1 до 3.',
      ['x']: 'Введите номер пункта меню.',
      []: 'Введите номер пункта меню.',
      ['1', 'Mira', '9']: 'Выберите класс от 1 до 3.',
    }.entries) {
      final lines = await play(entry.key);
      expect(lines.last, entry.value);
      expect(lines, isNot(contains('Каменный страж преграждает путь.')));
    }
  });
}
