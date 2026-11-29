export const PRESETS = [
  {
    label: "Uint8",
    value: "byte",
    note: "Один Uint8 занимает байт. Для трёх элементов нужно три байта.",
  },
  {
    label: "Int32",
    value: "integer",
    note: "У Int32 четыре байта на элемент. Три элемента займут 12 байт.",
  },
  {
    label: "Double",
    value: "floating",
    note: "У Double восемь байт на элемент. Для трёх элементов нужно 24 байта.",
  },
];

export function mainLines(mode) {
  const { label } = PRESETS.find((preset) => preset.value === mode);
  return [
    `final bytes = sizeOf<${label}>();`,
    "const count = 3;",
    "print(bytes * count);",
  ];
}

export function lines(mode) {
  return ["import 'dart:ffi';", "void main() {", ...mainLines(mode), "}"];
}
