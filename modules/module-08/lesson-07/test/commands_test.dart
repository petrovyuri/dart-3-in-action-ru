import 'dart:async';
import 'dart:convert';

import 'package:swords_and_magic/commands.dart';
import 'package:swords_and_magic/game.dart';
import 'package:test/test.dart';

void main() {
  test('границы пакетов не разрывают букву, команду или CRLF', () async {
    final bytes = utf8.encode('щит\r\n\nприём');
    final chunks = Stream.fromIterable(bytes.map((byte) => [byte]));
    final input = StreamIterator(commandLines(chunks, encoding: utf8));
    try {
      expect(await input.nextLine(), 'щит');
      expect(await input.nextLine(), '');
      expect(await input.nextLine(), 'приём');
      expect(await input.nextLine(), isNull);
    } finally {
      await input.cancel();
    }
  });

  test('команда выхода отменяет подписку до закрытия ввода', () async {
    var cancelled = false;
    final controller = StreamController<List<int>>(
      onCancel: () {
        cancelled = true;
      },
    );
    try {
      controller.add(utf8.encode('3\n'));
      await startGame(commandLines(controller.stream, encoding: utf8))
          .timeout(const Duration(seconds: 3));
      expect(cancelled, isTrue);
    } finally {
      await controller.close();
    }
  });
}
