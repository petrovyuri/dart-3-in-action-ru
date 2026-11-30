import 'dart:convert';
import 'dart:io';

import 'spells.dart';
import 'hero.dart';
import 'settings.dart';

const savePath = superMode ? 'super-save.json' : 'playerEntityJson.json';
const scoresPath = superMode ? 'super-records.json' : 'records.json';

void writeJson(String path, Object data) {
  final target = File(path).absolute;
  final scratch = target.parent.createTempSync('.swords-');
  try {
    final temp = File('${scratch.path}/data.json');
    temp.writeAsStringSync(jsonEncode(data), flush: true);
    temp.renameSync(target.path);
  } finally {
    scratch.deleteSync(recursive: true);
  }
}

Future<Map<String, dynamic>> loadGame() async {
  final text = await File(savePath).readAsString();
  final data = jsonDecode(text);
  if (data is! Map<String, dynamic> ||
      data['version'] is! int ||
      data['version'] != 1 ||
      data['name'] is! String ||
      (data['name'] as String).trim().isEmpty ||
      !['Воин', 'Паладин', 'Маг'].contains(data['class']) ||
      data['room'] is! int ||
      ![2, 3].contains(data['room']) ||
      data['waterLeft'] is! bool ||
      (data.containsKey('guardName') &&
          (data['guardName'] is! String ||
              (data['guardName'] as String).trim().isEmpty)) ||
      data['hero'] is! Map<String, dynamic> ||
      data['spells'] is! List) {
    throw const FormatException('Неверный формат сохранения');
  }
  final stats = data['hero'] as Map<String, dynamic>;
  for (final key in ['hp', 'mana', 'strength', 'armor']) {
    if (stats[key] is! int || stats[key] < 0) {
      throw const FormatException('Неверные характеристики героя');
    }
  }
  if (stats['hp'] < 1 ||
      stats['hp'] > Hero.maxHp ||
      stats['mana'] > Hero.maxMana ||
      !(data['spells'] as List).every(
        (s) => s is String && manaCost.containsKey(s),
      )) {
    throw const FormatException('Неверные данные героя');
  }
  return data;
}

// Данные уже проверены в loadGame.
Hero heroFromSave(Map<String, dynamic> data) {
  final stats = data['hero'];
  final hero = createHero(data['class']);
  hero.name = data['name'];
  hero.hp = stats['hp'];
  hero.mana = stats['mana'];
  hero.strength = stats['strength'];
  hero.armor = stats['armor'];
  hero.spells.addAll(List<String>.from(data['spells']));
  return hero;
}

Future<Map<String, int>> readScores() async {
  late final String text;
  try {
    text = await File(scoresPath).readAsString();
  } on PathNotFoundException {
    return {};
  }
  final data = jsonDecode(text);
  if (data is! Map<String, dynamic> ||
      !data.values.every((hp) => hp is int && hp >= 1 && hp <= Hero.maxHp)) {
    throw const FormatException('Неверная таблица рекордов');
  }
  return Map<String, int>.from(data);
}

Future<void> recordWin(String name, int hp) async {
  final lock = await File('$scoresPath.lock').open(mode: FileMode.append);
  try {
    await lock.lock(FileLock.blockingExclusive);
    final scores = await readScores();
    if (hp > (scores[name] ?? 0)) {
      scores[name] = hp;
      writeJson(scoresPath, scores);
      print('Личный рекорд: $name — $hp здоровья.');
    }
  } finally {
    await lock.close();
  }
}

Future<void> showScores() async {
  final scores = await readScores();
  if (scores.isEmpty) {
    print('Побед пока нет.');
    return;
  }
  final names = scores.keys.toList()
    ..sort((a, b) {
      final byHealth = scores[b]!.compareTo(scores[a]!);
      return byHealth == 0 ? a.compareTo(b) : byHealth;
    });
  for (final name in names) {
    print('$name — ${scores[name]}');
  }
}
