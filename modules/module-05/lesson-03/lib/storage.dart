import 'dart:convert';
import 'dart:io';

import 'spells.dart';
import 'hero.dart';

const savePath = 'playerEntityJson.json';
const scoresPath = 'records.json';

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

Map<String, dynamic> loadGame() {
  final data = jsonDecode(File(savePath).readAsStringSync());
  if (data is! Map<String, dynamic> ||
      data['version'] is! int ||
      data['version'] != 1 ||
      data['name'] is! String ||
      (data['name'] as String).trim().isEmpty ||
      !['Воин', 'Паладин', 'Маг'].contains(data['class']) ||
      data['room'] is! int ||
      ![2, 3].contains(data['room']) ||
      data['waterLeft'] is! bool ||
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
  final hero = Hero();
  hero.name = data['name'];
  hero.heroClass = data['class'];
  hero.hp = stats['hp'];
  hero.mana = stats['mana'];
  hero.strength = stats['strength'];
  hero.armor = stats['armor'];
  hero.spells.addAll(List<String>.from(data['spells']));
  return hero;
}

Map<String, int> readScores() {
  final file = File(scoresPath);
  if (!file.existsSync()) return {};
  final data = jsonDecode(file.readAsStringSync());
  if (data is! Map<String, dynamic> ||
      !data.values.every((hp) => hp is int && hp >= 1 && hp <= Hero.maxHp)) {
    throw const FormatException('Неверная таблица рекордов');
  }
  return Map<String, int>.from(data);
}

void recordWin(String name, int hp) {
  final lock = File('$scoresPath.lock').openSync(mode: FileMode.append);
  try {
    lock.lockSync(FileLock.blockingExclusive);
    final scores = readScores();
    if (hp > (scores[name] ?? 0)) {
      scores[name] = hp;
      writeJson(scoresPath, scores);
      print('Личный рекорд: $name — $hp здоровья.');
    }
  } finally {
    lock.closeSync();
  }
}

void showScores() {
  final scores = readScores();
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
