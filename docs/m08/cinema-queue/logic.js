export const PRESETS = [
  { label: "В кассе", value: "cash", add: "addLast", take: "removeFirst" },
  { label: "Онлайн", value: "online", add: "addFirst", take: "removeFirst" },
  { label: "С конца", value: "last", add: "addFirst", take: "removeLast" },
];

export function mainLines(mode) {
  const { add, take } = PRESETS.find((preset) => preset.value === mode);
  return [
    "final q = Queue<String>();",
    "q.add('Алексей');",
    "q.add('Мария');",
    `q.${add}('Иван');`,
    `print(q.${take}());`,
    "print(q.join(', '));",
  ];
}

export function lines(mode) {
  return [
    "import 'dart:collection';",
    "void main() {",
    ...mainLines(mode),
    "}",
  ];
}
