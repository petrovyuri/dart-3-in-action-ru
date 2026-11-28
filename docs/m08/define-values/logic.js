export const PRESETS = [
  { label: "Без ключа", value: "absent", runArgs: [] },
  { label: "900", value: "number", runArgs: ["-DVAR_3=900"] },
  { label: "abc", value: "text", runArgs: ["-DVAR_3=abc"] },
];

export function lines(mode) {
  const { runArgs } = PRESETS.find((item) => item.value === mode);
  return [
    "// " + ["dart", "run", ...runArgs, "main.dart"].join(" "),
    "void main() {",
    "  const given = bool.hasEnvironment('VAR_3');",
    "  const points = int.fromEnvironment(",
    "    'VAR_3', defaultValue: 1000,",
    "  );",
    "  print('Ключ передан: $given');",
    "  print('Очки: $points');",
    "}",
  ];
}
