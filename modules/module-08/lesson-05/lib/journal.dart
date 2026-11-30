import 'dart:async';
import 'dart:io';

const gameVersion = '0.0.15+15';

void runWithJournal(Future<void> Function() play) {
  final file = File('swords_and_magic.log');
  var canWrite = true;

  void record(String message) {
    if (!canWrite) return;
    try {
      final time = DateTime.now().toIso8601String();
      file.writeAsStringSync('[$time] $message\n', mode: FileMode.append);
    } on FileSystemException {
      canWrite = false;
      stderr.writeln('Не удалось записать журнал похода.');
    }
  }

  runZonedGuarded(
    play,
    (error, stack) {
      stderr.writeln('Ошибка игры: $error');
      record('Ошибка игры: $error\n$stack');
      exitCode = 1;
    },
    zoneValues: {#version: gameVersion},
    zoneSpecification: ZoneSpecification(
      print: (self, parent, zone, message) {
        parent.print(zone, message);
        record(message);
      },
    ),
  );
}
