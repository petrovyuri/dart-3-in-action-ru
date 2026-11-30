import 'dart:io';

import 'package:swords_and_magic/commands.dart';
import 'package:swords_and_magic/game.dart';

Future<void> main() async {
  await startGame(commandLines(stdin));
}
