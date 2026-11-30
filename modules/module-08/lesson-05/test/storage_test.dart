import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

void main() {
  final entry = File('bin/main.dart').absolute.path;
  late Directory folder;
  setUp(() => folder = Directory.systemTemp.createTempSync('swords-json-'));
  tearDown(() => folder.deleteSync(recursive: true));

  Future<String> play(List<String> lines) async {
    final process = await Process.start(Platform.resolvedExecutable, [
      entry,
    ], workingDirectory: folder.path);
    final output = process.stdout.transform(utf8.decoder).join();
    final errors = process.stderr.transform(utf8.decoder).join();
    process.stdin.write(lines.join('\n'));
    await process.stdin.close();
    expect(await process.exitCode, 0, reason: await errors);
    return output;
  }

  File file(String name) => File('${folder.path}/$name');

  test('второй запуск продолжает поход, рекорд переживает выход', () async {
    await play(['1', 'Mira', '3', '4', 'Typhunex', '2', '2', '3']);
    final save = file('playerEntityJson.json');
    final first = jsonDecode(save.readAsStringSync());
    expect(first['room'], 2);
    expect(first['name'], 'Mira');
    expect(first['class'], 'Маг');
    expect(
      first['guardName'],
      isA<String>().having((s) => s.trim(), 'имя', isNotEmpty),
    );
    expect(first['hero'], {'hp': 100, 'mana': 30, 'strength': 12, 'armor': 5});
    expect(first['spells'], contains('Tendrilex'));
    expect(first['waterLeft'], false);
    final second = await play([
      '2',
      '4',
      'Typhunex',
      '4',
      'Aquasphere',
      '2',
      '3',
    ]);
    expect(
      second,
      contains('На щите стража выгравировано имя: ${first['guardName']}.'),
    );
    expect(second, contains('Возвращается Mira. Комната 2. Мана: 30.'));
    expect(second, isNot(contains('В комнате вас ждёт: Пещерный волк.')));
    expect(second, isNot(contains('У источника.')));
    expect(jsonDecode(save.readAsStringSync())['room'], 3);
    final finish = await play([
      '2',
      '4',
      'Aquasphere',
      '3',
      '1',
      '3',
      '1',
      '1',
      '2',
      '3',
    ]);
    expect(finish, contains('Подземелье пройдено!'));
    final best = jsonDecode(file('records.json').readAsStringSync())['Mira'];
    expect(await play(['4', '3']), contains('Mira — $best'));
    final replay = jsonDecode(save.readAsStringSync());
    replay['hero']['hp'] = 30;
    save.writeAsStringSync(jsonEncode(replay));
    final again = await play([
      '2',
      '4',
      'Aquasphere',
      '3',
      '1',
      '3',
      '1',
      '1',
      '3',
    ]);
    expect(again, contains('Подземелье пройдено!'));
    expect(jsonDecode(file('records.json').readAsStringSync())['Mira'], best);
  });

  test('выход сохраняет файл, ошибки чтения возвращают в меню', () async {
    expect(await play(['2', '4', '3']), contains('Сохранений пока нет.'));
    final save = file('playerEntityJson.json');
    for (final broken in ['{', '[]', '{"version":7}']) {
      save.writeAsStringSync(broken);
      expect(await play(['2', '3']), contains('Файл сохранения повреждён'));
      expect(save.readAsStringSync(), broken);
    }
    file('records.json').writeAsStringSync('[]');
    expect(await play(['4', '3']), contains('Файл рекордов повреждён.'));
    expect(file('records.json').readAsStringSync(), '[]');
  });

  test('меню ждёт чтения сохранения и рекордов', () async {
    final output = await play(['2', '4', '3']);
    expect(
      const LineSplitter().convert(output),
      containsAllInOrder([
        'Открываем сохранение…',
        'Сохранений пока нет.',
        '1. Новая игра',
        'Читаем таблицу рекордов…',
        'Побед пока нет.',
        '1. Новая игра',
        'До встречи!',
      ]),
    );
  });

  test('таблица показывает лучшие результаты по здоровью и имени', () async {
    file('records.json').writeAsStringSync('{"Mira":65,"Tara":80,"Ada":80}');
    final output = await play(['4', '3']);
    expect(
      output.replaceAll('\r\n', '\n'),
      contains('Ada — 80\nTara — 80\nMira — 65'),
    );
  });
}
