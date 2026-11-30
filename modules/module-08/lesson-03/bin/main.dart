import 'dart:io';

import 'package:swords_and_magic/commands.dart';
import 'package:swords_and_magic/game.dart';
import 'package:swords_and_magic/journal.dart';

void main() {
  runWithJournal(() => startGame(commandLines(stdin)));
}
