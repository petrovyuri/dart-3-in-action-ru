import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

void main() {
  test('после ввода имени герой наносит один удар силой из листа', () async {
    final process = await Process.start(Platform.resolvedExecutable, [
      'bin/main.dart',
    ]);
    final output = process.stdout.transform(utf8.decoder).join();
    final errors = process.stderr.transform(utf8.decoder).join();
    process.stdin.writeln('Mira');
    await process.stdin.close();
    expect(await process.exitCode, 0, reason: await errors);
    final lines = const LineSplitter().convert(await output);
    expect(lines, contains('Имя: Mira'));
    expect(lines, contains('Сила: 12'));
    expect(lines.sublist(lines.length - 4), [
      'Каменный страж преграждает путь.',
      'Урон: 7',
      'Здоровье стража: 13',
      'Страж жив: true',
    ]);
  });
}
