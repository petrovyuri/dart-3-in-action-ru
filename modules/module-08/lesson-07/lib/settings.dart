const superMode = bool.fromEnvironment('SUPER_MODE');
final gameSeed =
    int.tryParse(const String.fromEnvironment('GAME_SEED')) ??
    (superMode ? 42 : null);
