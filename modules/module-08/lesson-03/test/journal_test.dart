import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

void main() {
  test(
    'журнал сохраняет реплики двух походов, меню остаётся читаемым',
    () async {
      final dir = await Directory.systemTemp.createTemp('swords-journal-');
      addTearDown(() => dir.delete(recursive: true));
      final entry = File('bin/main.dart').absolute.path;
      for (var i = 0; i < 2; i++) {
        final child = await Process.start(Platform.resolvedExecutable, [
          entry,
        ], workingDirectory: dir.path);
        final output = child.stdout.transform(utf8.decoder).join();
        final errors = child.stderr.transform(utf8.decoder).join();
        child.stdin.writeln('3');
        await child.stdin.close();
        expect(await child.exitCode, 0, reason: await errors);
        expect(
          const LineSplitter().convert(await output).first,
          'Мечи и Магия 0.0.14+14',
        );
      }
      final lines = await File('${dir.path}/swords_and_magic.log')
          .readAsLines();
      expect(
        lines.where((line) => line.endsWith(' До встречи!')),
        hasLength(2),
      );
      for (final line in lines) {
        expect(
          DateTime.tryParse(line.substring(1, line.indexOf(']'))),
          isNotNull,
        );
      }
    },
  );
}
