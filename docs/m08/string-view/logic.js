export const PRESETS = [
  {
    label: "MyString",
    value: "extension",
    type: "MyString",
    expression: "value[0]",
  },
  { label: "String", value: "string", type: "String", expression: "value[0]" },
  {
    label: "Проверка is",
    value: "check",
    type: "Object",
    expression: "value is String",
  },
];

export function mainLines(mode) {
  const { type, expression } = PRESETS.find((option) => option.value === mode);
  return [
    "void main() {",
    "  final word = MyString('Hello');",
    "  " + type + " value = word;",
    "  print(" + expression + ");",
    "}",
  ];
}

export function lines(mode) {
  return [
    "extension type MyString(String _) implements String {",
    "  int operator [](int index) => codeUnitAt(index);",
    "}",
    ...mainLines(mode),
  ];
}
