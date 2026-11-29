import 'dart:math';

int calculateDamage(int strength, int defense, {bool isCritical = false}) {
  final damage = max(0, strength - defense);
  return isCritical ? damage * 2 : damage;
}
