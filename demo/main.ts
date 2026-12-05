import {
  CONVERT_TARGETS,
  PRESETS,
  convertTheme,
  hslToHex,
  inputLabels,
  parseHex,
  parseHsl,
  presetById,
  resolveTheme,
  solidUiPreviewVars,
  type ConvertTarget,
  type PresetTheme,
} from "../src/index";

const THEME_KEY = "theme-engine-theme";

interface WebMcpTool {
  name: string;
  description: string;
  inputSchema: Record<string, unknown>;
  execute: (args: Record<string, unknown>) => Promise<string> | string;
}

let themeId = "dusk";
let colors: string[] = [];
let format: ConvertTarget = "css";

const themeSelect = document.querySelector<HTMLSelectElement>("#theme")!;
const formatSelect = document.querySelector<HTMLSelectElement>("#format")!;
const inputs = document.querySelector<HTMLDivElement>("#inputs")!;
const restore = document.querySelector<HTMLButtonElement>("#restore")!;
const stage = document.querySelector<HTMLDivElement>("#stage")!;
const exported = document.querySelector<HTMLPreElement>("#export")!;
const status = document.querySelector<HTMLParagraphElement>("#status")!;
const form = document.querySelector<HTMLFormElement>("#theme-form")!;

function current(): PresetTheme {
  return presetById(themeId) ?? PRESETS[0];
}

function authored(): string[] {
  return [...(current().recipe?.colors ?? [])];
}

function dirty(): boolean {
  const base = authored();
  return colors.length !== base.length || colors.some((color, index) => color.toLowerCase() !== base[index].toLowerCase());
}

function say(message: string) {
  status.textContent = message;
}

function paint() {
  const theme = current();
  const tokens = resolveTheme(theme, colors);
  const vars = solidUiPreviewVars(tokens);
  for (const [name, value] of Object.entries(vars)) stage.style.setProperty(name, value);
  stage.style.colorScheme = theme.scheme;

  const link = hslToHex(parseHsl(tokens.link));
  const running = hslToHex(parseHsl(tokens.statusRunning));
  const failed = hslToHex(parseHsl(tokens.statusError));
  const bar2 = hslToHex(parseHsl(tokens.toolbar2));
  const bar2Ink = hslToHex(parseHsl(tokens.toolbar2Accent));
  const bar3 = hslToHex(parseHsl(tokens.toolbar3));
  const bar3Ink = hslToHex(parseHsl(tokens.toolbar3Accent));

  stage.innerHTML = `
    <div class="world">
      <div class="panel">
        <strong>Card title</strong>
        <p>Secondary text on a panel.</p>
        <a href="#preview" style="color:${link}">A link</a>
        <div class="chips">
          <span style="background:${hslToHex(parseHsl(tokens.copper))};color:${hslToHex(parseHsl(tokens.copperInk))}">Primary</span>
          <span style="background:${running}26;color:${running}">Running</span>
          <span style="background:${failed}26;color:${failed}">Failed</span>
        </div>
      </div>
      <div class="toolbars">
        <div style="background:${bar2};color:${bar2Ink};border-color:${hslToHex(parseHsl(tokens.toolbar2Border))}">Toolbar</div>
        <div style="background:${bar3};color:${bar3Ink};border-color:${hslToHex(parseHsl(tokens.toolbar3Border))}">Another toolbar</div>
      </div>
    </div>`;

  const linkEl = stage.querySelector("a");
  linkEl?.addEventListener("click", (event) => event.preventDefault());

  exported.textContent = convertTheme(theme, format, colors);
  restore.setAttribute("aria-disabled", dirty() ? "false" : "true");
  restore.title = dirty() ? "" : `${theme.name} is already using its own colors`;
}

function renderInputs() {
  const labels = inputLabels(current());
  inputs.replaceChildren();
  labels.forEach((label, index) => {
    const field = document.createElement("label");
    field.className = "color-field";
    field.append(document.createTextNode(label));
    const picker = document.createElement("input");
    picker.type = "color";
    picker.name = label.toLowerCase();
    picker.value = parseHex(colors[index] ?? "") ? colors[index] : "#000000";
    picker.addEventListener("input", () => {
      const next = colors.slice();
      next[index] = picker.value;
      colors = next;
      paint();
    });
    field.append(picker);
    inputs.append(field);
  });
}

function selectTheme(id: string) {
  const theme = presetById(id);
  if (!theme) return;
  themeId = theme.id;
  colors = authored();
  themeSelect.value = theme.id;
  renderInputs();
  paint();
}

function fillSelects() {
  for (const theme of PRESETS) {
    const option = document.createElement("option");
    option.value = theme.id;
    option.textContent = `${theme.name} (${theme.scheme})`;
    themeSelect.append(option);
  }
  for (const target of CONVERT_TARGETS) {
    const option = document.createElement("option");
    option.value = target.id;
    option.textContent = target.label;
    formatSelect.append(option);
  }
}

function systemTheme(): "light" | "dark" {
  return window.matchMedia("(prefers-color-scheme: dark)").matches ? "dark" : "light";
}

function syncToggle() {
  const button = document.querySelector<HTMLButtonElement>("#theme-toggle");
  if (!button) return;
  const dark = document.documentElement.dataset.theme === "dark";
  button.setAttribute("aria-pressed", dark ? "true" : "false");
  button.setAttribute("aria-label", dark ? "Switch to light theme" : "Switch to dark theme");
}

fillSelects();
selectTheme("leather-light");
syncToggle();

themeSelect.addEventListener("change", () => selectTheme(themeSelect.value));
formatSelect.addEventListener("change", () => {
  const next = formatSelect.value as ConvertTarget;
  if (CONVERT_TARGETS.some((target) => target.id === next)) format = next;
  paint();
});

form.addEventListener("submit", (event) => {
  event.preventDefault();
  selectTheme(themeSelect.value);
});

restore.addEventListener("click", () => {
  if (!dirty()) {
    say(`${current().name} is already using its own colors.`);
    return;
  }
  colors = authored();
  renderInputs();
  paint();
  say("");
});

document.querySelector("#theme-toggle")?.addEventListener("click", () => {
  const next = document.documentElement.dataset.theme === "dark" ? "light" : "dark";
  document.documentElement.dataset.theme = next;
  try {
    localStorage.setItem(THEME_KEY, next);
  } catch {
    /* the page still switches for this visit */
  }
  syncToggle();
});

window.matchMedia("(prefers-color-scheme: dark)").addEventListener("change", () => {
  document.documentElement.dataset.theme = systemTheme();
  syncToggle();
});

function registerTools() {
  const mc = (document as Document & { modelContext?: { registerTool: (tool: WebMcpTool) => void } }).modelContext;
  if (!mc) return;

  mc.registerTool({
    name: "get_site_entrypoints",
    description: "Return the HCI Nerdz home, the demos index, and this theme engine page.",
    inputSchema: { type: "object", properties: {} },
    execute: () =>
      JSON.stringify({
        home: "https://hci-nerdz.github.io/",
        demos: "https://hci-nerdz.github.io/demos/",
        demo: "https://hci-nerdz.github.io/theme-engine/",
        repository: "https://github.com/HCI-Nerdz/theme-engine",
      }),
  });

  mc.registerTool({
    name: "list_themes",
    description: "List the built-in themes, the one on screen, and its input colors.",
    inputSchema: { type: "object", properties: {} },
    execute: () =>
      JSON.stringify({
        themes: PRESETS.map((theme) => ({ id: theme.id, name: theme.name, scheme: theme.scheme, labels: inputLabels(theme) })),
        selected: themeId,
        colors,
        format,
      }),
  });

  mc.registerTool({
    name: "apply_theme",
    description: "Show one built-in theme in the preview.",
    inputSchema: {
      type: "object",
      properties: { id: { type: "string", description: "Theme id, such as dusk or leather-light." } },
      required: ["id"],
    },
    execute: (args) => {
      const id = String(args.id ?? "");
      if (!presetById(id)) return JSON.stringify({ error: "unknown theme", id });
      selectTheme(id);
      return JSON.stringify({ selected: themeId, colors });
    },
  });

  mc.registerTool({
    name: "set_theme_inputs",
    description: "Replace the input colors of the theme on screen. Hex colors, one per input.",
    inputSchema: {
      type: "object",
      properties: { colors: { type: "array", items: { type: "string" } } },
      required: ["colors"],
    },
    execute: (args) => {
      const next = Array.isArray(args.colors) ? args.colors.map((color) => String(color)) : [];
      if (next.length !== inputLabels(current()).length || next.some((color) => !parseHex(color))) {
        return JSON.stringify({ error: "colors must match this theme's inputs" });
      }
      colors = next.map((color) => hslToHex(parseHex(color)!));
      renderInputs();
      paint();
      return JSON.stringify({ selected: themeId, colors });
    },
  });
}

registerTools();
