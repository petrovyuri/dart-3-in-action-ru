const manaCost = <String, int>{
  'Skyflare': 10,
  'Tendrilex': 15,
  'Stormix': 20,
  'Earthlynx': 10,
  'Aquasphere': 5,
  'Sunweave': 10,
  'Typhunex': 20,
  'Whirlora': 15,
};

const spellDamage = <String, int>{
  'Tendrilex': 5,
  'Stormix': 18,
  'Earthlynx': 10,
  'Aquasphere': 6,
  'Typhunex': 18,
  'Whirlora': 14,
};

Set<String> startingSpells(String heroClass) {
  switch (heroClass) {
    case 'Паладин':
      return {'Skyflare', 'Tendrilex', 'Stormix'};
    case 'Маг':
      return {'Earthlynx', 'Aquasphere', 'Sunweave', 'Typhunex', 'Whirlora'};
    default:
      return <String>{};
  }
}

bool canCast(Set<String> known, String name, int mana) {
  final cost = manaCost[name];
  return known.contains(name) && cost != null && mana >= cost;
}

String describeSpell(String name) {
  if (name == 'Skyflare' || name == 'Sunweave') return 'лечит на 20';
  if (name == 'Tendrilex') return '5 урона и срыв ответного удара';
  return '${spellDamage[name]} урона';
}
