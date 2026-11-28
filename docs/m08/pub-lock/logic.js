export const PRESETS = [
  { label: "get", value: "get", command: "get", constraint: "^0.2.1" },
  {
    label: "upgrade",
    value: "upgrade",
    command: "upgrade",
    constraint: "^0.2.1",
  },
  {
    label: "Без каретки",
    value: "exact",
    command: "upgrade",
    constraint: "0.2.1",
  },
];

export function lines(mode) {
  const { command, constraint } = PRESETS.find((item) => item.value === mode);
  return [
    "# pubspec.yaml",
    "dependencies:",
    "  faker_dart: " + constraint,
    "",
    "# Команда в терминале",
    "dart pub " + command,
  ];
}
