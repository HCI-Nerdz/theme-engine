<div align="center">

<a href="https://github.com/HCI-Nerdz/theme-engine/graphs/contributors"><img src="https://img.shields.io/github/contributors/HCI-Nerdz/theme-engine?style=flat" alt="Contributors"></a>
<a href="https://github.com/HCI-Nerdz/theme-engine/network/members"><img src="https://img.shields.io/github/forks/HCI-Nerdz/theme-engine?style=flat" alt="Forks"></a>
<a href="https://github.com/HCI-Nerdz/theme-engine/stargazers"><img src="https://img.shields.io/github/stars/HCI-Nerdz/theme-engine?style=flat" alt="Stars"></a>
<a href="https://github.com/HCI-Nerdz/theme-engine/issues"><img src="https://img.shields.io/github/issues/HCI-Nerdz/theme-engine?style=flat" alt="Issues"></a>
<a href="https://github.com/HCI-Nerdz/theme-engine/blob/main/LICENSE"><img src="https://img.shields.io/github/license/HCI-Nerdz/theme-engine?style=flat" alt="License"></a>

<h1>Theme engine</h1>

<p>Theme files, the colors they start from, and converters for the apps that paint them.</p>

<p>
  <a href="https://hci-nerdz.github.io/theme-engine/"><strong>Try the demo &raquo;</strong></a>
  &middot;
  <a href="https://hci-nerdz.github.io/demos/">Demos</a>
</p>

</div>

<details>
<summary>Table of Contents</summary>

- [About](#about)
- [Install](#install)
- [Demo](#demo)
- [Theme file](#theme-file)
- [Presets](#presets)
- [Converters](#converters)
- [Built with](#built-with)
- [License](#license)

</details>

## About

A theme is one scheme: light or dark. The file records the paint and, when the theme is built from colors, the input colors and the pattern that derives the rest.

An app picks a light theme and a dark theme separately. Changing an input color rebuilds the derived colors. Any one of those colors can still be edited on its own.

## Install

```sh
npm install @hci-nerdz/theme-engine
```

The package publishes from this repository as `@hci-nerdz/theme-engine`. The first release is not on npm yet.

## Demo

The demo lists the built-in themes, their input colors, a preview, and the same theme written out as CSS or another styling language.

[https://hci-nerdz.github.io/theme-engine/](https://hci-nerdz.github.io/theme-engine/)

## Theme file

```json5
{
  "themeEngine": 1,
  "name": "Leather",
  "scheme": "dark",
  "recipe": { "pattern": "ground-accent", "colors": ["#16120f", "#d39a62"], "labels": ["Ground", "Accent"] },
  "authoredColors": ["#16120f", "#d39a62"],
  "tokens": { "surface0": "25 12% 8%" }
}
```

`tokens` are HSL triplets (`H S% L%`). While the live colors match `authoredColors`, the hand-tuned tokens are used. A different color re-derives the palette.

An older pair file (`rundockTheme` with `modes.light` and `modes.dark`) is read as two themes.

## Presets

| Id | Scheme | Inputs | Look |
| --- | --- | --- | --- |
| `leather-light` | light | ground, accent | Parchment and copper |
| `leather-dark` | dark | ground, accent | Walnut and copper |
| `paper` | light | accent | White. The ground stays white |
| `oled` | dark | accent | True black. The ground stays black |
| `day` | light | tint | Cool near-neutral paper |
| `dusk` | dark | tint | Cool near-neutral charcoal |
| `pastels-light` | light | lilac, mint, blush | Soft pastel grounds |
| `pastels-dark` | dark | lilac, mint, blush | The same pastels on a soft dark ground |

Dusk is not brown. Leather is the brown one.

## Converters

`convertTheme(doc, target)` writes one of:

- CSS custom properties, using the engine's token names
- solid-ui variables
- SCSS variables
- a XAML resource dictionary
- dui `ThemeColors` as D (`ColorRgba.rgb`)
- Android `colors.xml`
- SwiftUI `Color` values
- a W3C design-token document

Component parts (a button face, a field outline, a card) are named in this same format. A kit binds its own names to those parts. solid-ui is the Kobalte kit that reads `--background` and `--primary`. Solid itself has no theme file. dui binds `ThemeColors` to the same parts.

## D / dui / dew Runtime Integration

Add `theme-engine` via DUB (`dub.sdl`) to load theme documents, run palette recipes, detect the OS light/dark scheme, and bind `ThemeEngineController` directly to `DuiApp`:

```d
import dui;
import theme_engine;

ThemeEngineController themeCtrl;
themeCtrl.initDefaults(detectSystemThemeMode(), "day", "dusk");
themeCtrl.applyTo(app);
```

<p align="right"><a href="#theme-engine">Back to top</a></p>

## Built with

- **Language** — TypeScript
- **Demo** — Vite

<p align="right"><a href="#theme-engine">Back to top</a></p>

## License

MIT. See [LICENSE](LICENSE).

<p align="right"><a href="#theme-engine">Back to top</a></p>
