export const PRESETS = [
  { label: "Сразу", value: "sync" },
  { label: "Таймер", value: "timer" },
  { label: "С catch", value: "caught" },
];

const actions = {
  sync: ["    fail();"],
  timer: ["    Timer.run(fail);"],
  caught: [
    "    Timer.run(() {",
    "      try {",
    "        fail();",
    "      } catch (e) {",
    "        print('В комнате');",
    "      }",
    "    });",
  ],
};

export function lines(mode) {
  return [
    "import 'dart:async';",
    "",
    "void fail() => throw StateError('Кофемашина');",
    "",
    "void main() {",
    "  runZonedGuarded(() {",
    ...actions[mode],
    "  }, (e, s) => print('В зоне'));",
    "  print('Конец main');",
    "}",
  ];
}
