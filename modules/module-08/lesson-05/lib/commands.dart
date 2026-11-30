import 'dart:async';
import 'dart:convert';
import 'dart:io';

// В одном пакете могут прийти часть строки или сразу несколько команд.
Stream<String> commandLines(
  Stream<List<int>> bytes, {
  Encoding encoding = systemEncoding,
}) async* {
  final line = <int>[];
  await for (final chunk in bytes) {
    for (final byte in chunk) {
      if (byte == 10) {
        if (line.isNotEmpty && line.last == 13) line.removeLast();
        yield encoding.decode(line);
        line.clear();
      } else {
        line.add(byte);
      }
    }
  }
  if (line.isNotEmpty) yield encoding.decode(line);
}

extension CommandReader on StreamIterator<String> {
  Future<String?> nextLine() async {
    if (await moveNext()) return current;
    return null;
  }
}
