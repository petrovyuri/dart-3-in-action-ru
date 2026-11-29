import 'dart:convert';
import 'dart:io';

import 'package:swords_and_magic/damage.dart';
import 'package:test/test.dart';

Future<List<String>> play(List<String> input, {String? chance}) async {
  final process = await Process.start(Platform.resolvedExecutable, [
    if (chance == null)
      'bin/main.dart'
    else ...[
      'test/guard_scenario.dart',
      chance,
    ],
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
  const windup = 'Страж замахивается для тяжёлого удара!';
  const normal = 'Страж готовит обычный удар.';
  const block = 'Щит принял удар. Герой не ранен.';
  const win = 'Страж повержен. Проход открыт!';
  const loss = 'Герой пал в бою.';
  test('удвоение после вычета защиты', () {
    expect(calculateDamage(12, 5), 7);
    expect(calculateDamage(12, 5, isCritical: true), 14);
    expect(calculateDamage(3, 5, isCritical: true), 0);
  });
  test('щит на втором ходу и добивающий удар на четвёртом', () async {
    final lines = await play(['1', '3', '1', '1'], chance: '0');
    expect(
      lines,
      containsAllInOrder([
        normal,
        '1. Ударить мечом',
        'Удар мечом: 7. Здоровье стража: 13.',
        'Ход 2. Здоровье героя: 90. Здоровье стража: 13.',
        windup,
        '3. Прикрыться щитом',
        block,
        'Ход 3. Здоровье героя: 90. Здоровье стража: 13.',
        normal,
        'Ход 4. Здоровье героя: 80. Здоровье стража: 6.',
        windup,
        'Удар мечом: 7. Здоровье стража: 0.',
        win,
      ]),
    );
    expect(lines.where((s) => s.startsWith('Страж наносит')), hasLength(2));
    expect(lines.last, win);
  });
  test('две атаки без крита дают стражу нанести тяжёлый удар', () async {
    final lines = await play(['1', '1'], chance: '0');
    expect(
      lines,
      containsAllInOrder([
        windup,
        'Страж наносит 100 урона. Здоровье героя: 0.',
        loss,
      ]),
    );
    expect(lines.last, loss);
  });
  test('критическим ударом можно успеть победить на замахе', () async {
    final lines = await play(['1', '1'], chance: '1');
    expect(lines.where((s) => s == 'Критический удар!'), hasLength(2));
    expect(lines.where((s) => s.startsWith('Страж наносит')), hasLength(1));
    expect(lines.last, win);
  });
  test(
    'ошибки ввода сохраняют замах и здоровье, щит действует и на обычном ходу',
    () async {
      final lines = await play(['3', '', '01', ' 2 '], chance: '0');
      expect(
        lines.where(
          (s) => s == 'Ход 2. Здоровье героя: 100. Здоровье стража: 20.',
        ),
        hasLength(3),
      );
      expect(lines.where((s) => s == windup), hasLength(3));
      expect(lines.where((s) => s == block), hasLength(1));
      expect(lines.last, 'Отступление');
    },
  );
  test('новая игра восстанавливает здоровье и первый ход', () async {
    final lines = await play([
      '0',
      '2',
      '1',
      '',
      '3',
      '3',
      '2',
      '1',
      ' Mira ',
      '2',
      '2',
      '3',
    ]);
    expect(
      lines,
      containsAllInOrder([
        'Выберите пункт меню от 1 до 3.',
        'Сохранений пока нет.',
        'Имя: Герой',
        'Класс: Маг',
        'Сила: 12',
        normal,
        block,
        'Отступление',
        'Имя: Mira',
        'Класс: Паладин',
        normal,
        'Отступление',
        'До встречи!',
      ]),
    );
    expect(
      lines.where(
        (s) => s == 'Ход 1. Здоровье героя: 100. Здоровье стража: 20.',
      ),
      hasLength(2),
    );
  });
  test('конец ввода в бою завершает партию', () async {
    final lines = await play(['1', 'Mira', '1']);
    expect(
      lines,
      containsAllInOrder(['Класс: Воин', normal, '3. Прикрыться щитом']),
    );
    expect(lines, isNot(contains(loss)));
  });
}
