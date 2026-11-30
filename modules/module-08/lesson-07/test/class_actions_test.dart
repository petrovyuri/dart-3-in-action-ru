import 'dart:convert';
import 'dart:io';

import 'package:swords_and_magic/hero.dart';
import 'package:test/test.dart';

void main() {
  final entry = File('bin/main.dart').absolute.path;

  Future<String> atGuard(
    String role,
    List<String> book,
    List<String> commands, {
    int hp = 70,
    int mana = 30,
  }) async {
    final dir = Directory.systemTemp.createTempSync('swords-action-');
    addTearDown(() => dir.deleteSync(recursive: true));
    File('${dir.path}/playerEntityJson.json').writeAsStringSync(
      jsonEncode({
        'version': 1,
        'name': 'Mira',
        'class': role,
        'room': 2,
        'hero': {'hp': hp, 'mana': mana, 'strength': 12, 'armor': 5},
        'spells': book,
        'waterLeft': false,
      }),
    );
    final proc = await Process.start(Platform.resolvedExecutable, [
      entry,
    ], workingDirectory: dir.path);
    final out = proc.stdout.transform(utf8.decoder).join();
    final err = proc.stderr.transform(utf8.decoder).join();
    proc.stdin.writeln(['2', ...commands, '2', '3'].join('\n'));
    await proc.stdin.close();
    expect(await proc.exitCode, 0, reason: await err);
    return out;
  }

  test('воин ждёт замаха и контратакует сквозь пять единиц брони', () async {
    final log = await atGuard('Воин', [], ['5', '3', '5']);
    expect(log, contains('Для контратаки дождитесь тяжёлого замаха.'));
    expect(log, contains('Контратака: 11 урона.'));
    expect(log, contains('Ход 3. Здоровье героя: 70. Здоровье противника: 9.'));
    expect(Warrior().useAction(100, true)!.damage, 0);
  });
  test('маг связывает стража на замахе и тратит ману один раз', () async {
    final log = await atGuard('Маг', ['Tendrilex'], ['3', '5', '5'], mana: 15);
    expect(log, contains('Tendrilex! Осталось маны: 0.'));
    expect(
      log,
      contains('Ход 3. Здоровье героя: 70. Здоровье противника: 15.'),
    );
    expect(log, contains('Не хватает маны.'));
    expect('Ход 3.'.allMatches(log), hasLength(2));
  });
  test('маг без свитка сохраняет ход', () async {
    final log = await atGuard('Маг', ['Earthlynx'], ['5']);
    expect(log, contains('Герой не знает такого заклинания.'));
    expect('Ход 1.'.allMatches(log), hasLength(2));
  });
  test('паладин лечится и получает ответ противника', () async {
    final log = await atGuard('Паладин', ['Skyflare'], ['5'], hp: 90, mana: 10);
    expect(log, contains('Skyflare! Осталось маны: 0.'));
    expect(log, contains('После лечения здоровье: 100.'));
    expect(
      log,
      contains('Ход 2. Здоровье героя: 90. Здоровье противника: 20.'),
    );
  });
  test('полное здоровье не тратит ману и ход паладина', () async {
    final log = await atGuard('Паладин', ['Skyflare'], ['5'], hp: 100);
    expect(log, contains('Здоровье уже полное.'));
    expect('Ход 1.'.allMatches(log), hasLength(2));
    expect(log, isNot(contains('Skyflare!')));
  });
}
