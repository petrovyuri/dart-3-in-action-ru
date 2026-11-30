import 'dart:convert';
import 'dart:io';

import 'package:swords_and_magic/spells.dart';
import 'package:test/test.dart';

Future<List<String>> play(
  List<String> commands, {
  bool menu = false,
  String heroClass = 'Воин',
}) async {
  final folder = Directory.systemTemp.createTempSync('swords-test-');
  addTearDown(() => folder.deleteSync(recursive: true));
  final process = await Process.start(Platform.resolvedExecutable, [
    File(menu ? 'bin/main.dart' : 'test/dungeon_scenario.dart').absolute.path,
    if (!menu) heroClass,
  ], workingDirectory: folder.path);
  final output = process.stdout.transform(utf8.decoder).join();
  final errors = process.stderr.transform(utf8.decoder).join();
  process.stdin.encoding = systemEncoding;
  for (final command in commands) {
    process.stdin.writeln(command);
  }
  await process.stdin.close();
  expect(await process.exitCode, 0, reason: await errors);
  return const LineSplitter().convert(await output);
}

void main() {
  test(
    'опечатка сохраняет ход, словесные команды работают как номера',
    () async {
      final words = await play(['щт', ' ЩИТ ', 'ПрИёМ', '  ОтСтУпИтЬ ']);
      final numbers = await play(['?', '3', '5', '2']);
      expect(words, numbers);
      expect(words.where((line) => line.startsWith('Ход 1.')), hasLength(2));
      expect(words, contains('Контратака: 16 урона.'));
      expect(words, contains('Отступление'));
    },
  );
  test('ответ волка объявляется только после пропущенной защиты', () async {
    final log = await play(['щит', 'удар', 'удар', '3', '2']);
    const reply = 'Пещерный волк готовится ответить…';
    expect(log.where((line) => line == reply), hasLength(1));
    expect(
      log,
      containsAllInOrder([
        'Щит принял удар. Герой не ранен.',
        'Удар мечом: 12. Здоровье противника: 6.',
        reply,
        'Пещерный волк наносит 16 урона. Здоровье героя: 84.',
        'Победа! Проход открыт.',
      ]),
    );
  });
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
        matches(RegExp(r'^Имя: \S')),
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
  test('каждой партии принадлежит свой набор, цены есть для всех стартовых заклинаний', () {
    final first = startingSpells('Маг');
    final second = startingSpells('Маг');
    expect(first.add('Tendrilex'), isTrue);
    expect(first.add('Tendrilex'), isFalse);
    expect(second.contains('Tendrilex'), isFalse);
    expect(startingSpells('Воин'), isEmpty);
    for (final name in {...first, ...startingSpells('Паладин')}) {
      final cost = manaCost[name]!;
      expect(canCast({name}, name, cost), isTrue);
      expect(canCast({name}, name, cost - 1), isFalse);
      expect(describeSpell(name), isNot(contains('null')));
    }
    expect(canCast({'Опечатка'}, 'Опечатка', 50), isFalse);
  });
  test(
    'маг учит заклинание, восстанавливает ману и срывает замах стража',
    () async {
      final log = await play([
        '4',
        'Typhunex',
        '2',
        '1',
        '4',
        'Tendrilex',
        '4',
        'Earthlynx',
        '4',
        'Aquasphere',
        '3',
        '1',
        '3',
        '1',
        '1',
      ], heroClass: 'Маг');
      expect(
        log,
        containsAllInOrder([
          'Typhunex! Осталось маны: 10.',
          'На свитке начертано Tendrilex. Вы выучили заклинание.',
          'Мана: 30. Источник иссяк.',
          'Каменный страж замахивается для тяжёлого удара!',
          'Tendrilex! Осталось маны: 15.',
          'Корни сковали противника. Ответного удара нет.',
          'Earthlynx! Осталось маны: 5.',
          'Aquasphere! Осталось маны: 0.',
          'Подземелье пройдено! Здоровье: 75. Мана: 0.',
        ]),
      );
    },
  );
  test('неудача и отмена не тратят ход, лечение ограничено сотней и допускает ответ', () async {
    final log = await play([
      '4',
      '0',
      '4',
      'Tendrilex',
      '4',
      'Sunweave',
      '4',
      'Aquasphere',
      '4',
      'Sunweave',
      '4',
      'Typhunex',
      '2',
    ], heroClass: 'Маг');
    expect(log.where((s) => s.startsWith('Ход 1.')), hasLength(4));
    expect(
      log,
      containsAllInOrder([
        'Герой не знает такого заклинания.',
        'Здоровье уже полное.',
        'Aquasphere! Осталось маны: 25.',
        'Пещерный волк наносит 7 урона. Здоровье героя: 93.',
        'Sunweave! Осталось маны: 15.',
        'После лечения здоровье: 100.',
        'Пещерный волк наносит 16 урона. Здоровье героя: 84.',
        'Не хватает маны.',
        'Отступление',
      ]),
    );
    expect(log.where((s) => s.startsWith('Ход 3.')), hasLength(2));
  });
  test('паладин узнаёт знакомый свиток, конец ввода во время выбора завершает поход', () async {
    final log = await play(['4', 'Stormix', '3', '4'], heroClass: 'Паладин');
    expect(log, contains('Вы уже знаете заклинание со свитка: Tendrilex.'));
    expect(log.last, 'Введите название или 0, чтобы вернуться.');
    expect(log.where((s) => s.startsWith('Tendrilex:')), hasLength(2));
  });
}
