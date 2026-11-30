import 'package:swords_and_magic/hero.dart';
import 'package:swords_and_magic/storage.dart';
import 'package:test/test.dart';

void main() {
  test('здоровье, мана и свитки принадлежат каждому герою', () {
    final mage = Mage();
    final warrior = Warrior();
    mage.takeDamage(35);
    mage.heal(20);
    expect(mage.hp, 85);
    mage.heal(20);
    expect(mage.hp, Hero.maxHp);
    mage.takeDamage(105);
    expect(mage.hp, 0);
    mage.restoreMana(40);
    mage.spells.add('Tendrilex');
    expect(mage.mana, Hero.maxMana);
    expect(warrior.hp, 100);
    expect(warrior.mana, 30);
    expect(warrior.spells, isEmpty);
  });

  test('герой восстанавливает все поля старой записи', () {
    final data = {
      'name': 'Мира',
      'class': 'Маг',
      'room': 2,
      'version': 1,
      'spells': ['Tendrilex'],
      'waterLeft': false,
      'hero': {'hp': 73, 'mana': 5, 'strength': 16, 'armor': 8},
    };
    final hero = heroFromSave(data);
    expect(hero.name, 'Мира');
    expect(hero.heroClass, 'Маг');
    expect(hero.spells, {'Tendrilex'});
    expect(hero.statsForSave(), data['hero']);
  });
}
