import { el, presets, ready } from "../../kit/ui.js";
import { results } from "./data.js";
import { mainLines, PRESETS } from "./logic.js";

const output = document.getElementById("console");
const caption = document.getElementById("caption");
const code = document.getElementById("code");
let mode = PRESETS[0].value;

function clear() {
  code.replaceChildren(...mainLines(mode).map((line) => el("li", {}, line)));
  output.textContent = "";
  output.classList.add("has-cursor");
  caption.textContent = "Сколько байтов займут три элемента?";
}

const buttons = presets(
  document.getElementById("presets"),
  PRESETS,
  (value) => {
    mode = value;
    clear();
  },
);

document.getElementById("run").addEventListener("click", () => {
  output.textContent = results[mode].join("\n");
  output.classList.remove("has-cursor");
  caption.textContent = PRESETS.find((preset) => preset.value === mode).note;
});

document.getElementById("reset").addEventListener("click", () => {
  mode = PRESETS[0].value;
  buttons.setActive(0);
  clear();
});

buttons.setActive(0);
clear();
ready();
