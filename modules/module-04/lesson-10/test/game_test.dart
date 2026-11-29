import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

Future<List<String>> play(List<String> commands, {bool menu = false}) async {
  final process = await Process.start(Platform.resolvedExecutable, [
    menu ? 'bin/main.dart' : 'test/dungeon_scenario.dart',
  ]);
  final output = process.stdout.transform(utf8.decoder).join();
  final errors = process.stderr.transform(utf8.decoder).join();
  for (final command in commands) {
    process.stdin.writeln(command);
  }
  await process.stdin.close();
  expect(await process.exitCode, 0, reason: await errors);
  return const LineSplitter().convert(await output);
}

void main() {
  const wolf = ['1', '1'];
  const guard = ['1', '3', '1', '1'];
  const spider = ['1', '3', '1', '3', '1', '1'];
  test(
    'защита зависит от противника, здоровье переходит между комнатами',
    () async {
      final log = await play([...wolf, '3', ...guard, '1', ...spider]);
      expect(
        log,
        containsAllInOrder([
          'Удар мечом: 12. Здоровье противника: 6.',
          'У источника. Здоровье: 93/100. Мана: 30/50.',
          'Удар мечом: 7. Здоровье противника: 13.',
          'У источника. Здоровье: 73/100. Мана: 30/50.',
          'Здоровье: 93. Источник иссяк.',
          'Удар мечом: 4. Здоровье противника: 11.',
          'Подземелье пройдено! Здоровье: 78. Мана: 30.',
        ]),
      );
    },
  );
  test('воду можно потратить на ману только один раз', () async {
    final log = await play([...wolf, '9', '2', ...guard, ...spider]);
    expect(
      log,
      containsAllInOrder([
        'Выберите пункт от 1 до 3.',
        'Мана: 50. Источник иссяк.',
        'Подземелье пройдено! Здоровье: 58. Мана: 50.',
      ]),
    );
    expect(log.where((s) => s.startsWith('У источника')), hasLength(1));
  });
  test(
    'лечение ограничено максимумом, тяжёлый удар стража завершает поход',
    () async {
      final log = await play([...wolf, '1', '1', '1']);
      expect(
        log,
        containsAllInOrder([
          'Здоровье: 100. Источник иссяк.',
          'Каменный страж замахивается для тяжёлого удара!',
          'Каменный страж наносит 100 урона. Здоровье героя: 0.',
          'Герой пал в бою.',
        ]),
      );
      expect(log.last, 'Герой пал в бою.');
    },
  );
  test('ошибка команды не тратит ход, отступление заканчивает поход', () async {
    final log = await play(['x', '3', '2']);
    expect(log.where((s) => s.startsWith('Ход 1.')), hasLength(2));
    expect(log.last, 'Отступление');
  });
  test('конец ввода у источника останавливает поход', () async {
    final log = await play(wolf);
    expect(log.where((s) => s.startsWith('В комнате')), hasLength(1));
    expect(log, contains('У источника. Здоровье: 93/100. Мана: 30/50.'));
  });
  test('после отступления новая партия получает свежие карты', () async {
    final log = await play([
      '1',
      'Mira',
      '3',
      '2',
      '1',
      '',
      '1',
      '2',
      '3',
    ], menu: true);
    expect(
      log,
      containsAllInOrder([
        'Имя: Mira',
        'Класс: Маг',
        'Сила: 12',
        'Отступление',
        'Имя: Герой',
        'Класс: Воин',
        'До встречи!',
      ]),
    );
    expect(
      log.where(
        (s) => s == 'Ход 1. Здоровье героя: 100. Здоровье противника: 18.',
      ),
      hasLength(2),
    );
  });
}
