sealed class BattleAction {
  const BattleAction();
}

final class Strike extends BattleAction {
  const Strike();
}

final class Retreat extends BattleAction {
  const Retreat();
}

final class Guard extends BattleAction {
  const Guard();
}

final class Spellbook extends BattleAction {
  const Spellbook();
}

final class Special extends BattleAction {
  const Special();
}

final class UnknownAction extends BattleAction {
  const UnknownAction();
}

extension BattleCommand on String {
  BattleAction toBattleAction() {
    return switch (trim().toLowerCase()) {
      '1' || 'удар' => const Strike(),
      '2' || 'отступить' => const Retreat(),
      '3' || 'щит' => const Guard(),
      '4' || 'книга' => const Spellbook(),
      '5' || 'приём' => const Special(),
      _ => const UnknownAction(),
    };
  }
}
