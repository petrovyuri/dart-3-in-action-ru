export const PRESETS = [
  { label: "Тот же герой", value: "same", second: "a" },
  { label: "Те же поля", value: "equal", second: "Hero('Yura', 30)" },
  { label: "Другой возраст", value: "older", second: "Hero('Yura', 31)" },
];

export function mainLines(mode) {
  const { second } = PRESETS.find((option) => option.value === mode);
  return [
    "void main() {",
    "  final a = Hero('Yura', 30);",
    "  final b = " + second + ";",
    "  final heroes = {a, b};",
    "  print('identical: ${identical(a, b)}');",
    "  print('==: ${a == b}');",
    "  print('В Set: ${heroes.length}');",
    "}",
  ];
}

export function lines(mode) {
  return [
    "class Hero {",
    "  final String name;",
    "  final int age;",
    "  Hero(this.name, this.age);",
    "",
    "  @override",
    "  bool operator ==(Object other) {",
    "    if (identical(this, other)) return true;",
    "    return other is Hero && other.name == name && other.age == age;",
    "  }",
    "",
    "  @override",
    "  int get hashCode => Object.hash(name, age);",
    "}",
    "",
    ...mainLines(mode),
  ];
}
