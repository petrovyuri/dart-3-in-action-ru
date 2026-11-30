import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

void main() {
  test(
    'режимы по-разному переживают тяжёлый удар и сохраняются отдельно',
    () async {
      final folder = await Directory.systemTemp.createTemp('swords-modes-');
      addTearDown(() => folder.delete(recursive: true));
      final entry = File('bin/main.dart').absolute.path;
      Future<String> play(List<String> flags, List<String> commands) async {
        final child = await Process.start(Platform.resolvedExecutable, [
          'run',
          ...flags,
          entry,
        ], workingDirectory: folder.path);
        final output = child.stdout.transform(utf8.decoder).join();
        final errors = child.stderr.transform(utf8.decoder).join();
        child.stdin.encoding = systemEncoding;
        child.stdin.writeln(commands.join('\n'));
        await child.stdin.close();
        expect(await child.exitCode, 0, reason: await errors);
        return output;
      }

      const route = ['1', '', '3', '4', 'Typhunex', '2', '3', '1'];
      final normal = await play(['-DGAME_SEED=42'], [...route, '3']);
      expect(normal, contains('Режим: NORMAL.'));
      expect(normal, contains('Герой пал в бою.'));
      final save = File('${folder.path}/playerEntityJson.json');
      final original = await save.readAsString();
      final first = await play(['-DSUPER_MODE=true'], [...route, '2', '3']);
      final second = await play(
        ['-DSUPER_MODE=true', '-DGAME_SEED=42'],
        [...route, '2', '3'],
      );
      expect(first, second);
      expect(
        first,
        contains('Режим SUPER поглотил удар. Здоровье героя: 100.'),
      );
      expect(first, isNot(contains('Герой пал в бою.')));
      expect(await save.readAsString(), original);
      expect(await File('${folder.path}/super-save.json').exists(), isTrue);
    },
  );
}
