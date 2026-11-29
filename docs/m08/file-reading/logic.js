export const PRESETS = [
  {
    label: "Текст",
    value: "text",
    method: "readAsString",
    note: "В тексте сохранился перевод строки.",
  },
  {
    label: "Байты",
    value: "bytes",
    method: "readAsBytes",
    note: "Буква Я занимает два байта в UTF-8. Следом идут LF и цифра 2.",
  },
  {
    label: "Строки",
    value: "lines",
    method: "readAsLines",
    note: "В списке две строки. Перевод строки в них не вошёл.",
  },
];

export function mainLines(mode) {
  const { method } = PRESETS.find((preset) => preset.value === mode);
  return [
    "final f = File('file.txt');",
    "await f.writeAsString('Я\\n2');",
    `final data = await f.${method}();`,
    "print(data);",
  ];
}

export function lines(mode) {
  return [
    "import 'dart:io';",
    "Future<void> main() async {",
    "  final temp = await Directory.systemTemp.createTemp('dart_read_');",
    "  final previous = Directory.current;",
    "  try {",
    "    Directory.current = temp;",
    ...mainLines(mode),
    "  } finally {",
    "    Directory.current = previous;",
    "    await temp.delete(recursive: true);",
    "  }",
    "}",
  ];
}
