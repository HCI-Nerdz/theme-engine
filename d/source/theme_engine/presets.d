module theme_engine.presets;

import theme_engine.color;
import theme_engine.document;
import theme_engine.recipe;
import theme_engine.tokens;

struct PresetTheme {
    string id;
    ThemeDocument doc;
}

enum DEFAULT_LIGHT_ID = "leather-light";
enum DEFAULT_DARK_ID = "leather-dark";

private EngineTokens leatherLightTokens() @safe pure {
    EngineTokens t;
    t.surface0 = "40 33% 95%";
    t.surface1 = "40 40% 98.5%";
    t.surface2 = "38 24% 91%";
    t.surface3 = "36 20% 86%";
    t.borderSubtle = "35 18% 84%";
    t.borderStrong = "32 12% 54%";
    t.toolbar1 = "36 25% 89.5%";
    t.toolbar1Border = "33 18% 79%";
    t.toolbar2 = "165 21% 90.5%";
    t.toolbar2Border = "165 18% 78%";
    t.toolbar2Accent = "168 55% 24%";
    t.toolbar3 = "214 25% 91.5%";
    t.toolbar3Border = "214 20% 80%";
    t.toolbar3Accent = "212 44% 32%";
    t.textPrimary = "28 18% 14%";
    t.textMuted = "30 10% 36%";
    t.copper = "18 62% 38%";
    t.copperInk = "40 40% 98.5%";
    t.link = "16 62% 33%";
    t.linkHover = "14 64% 26%";
    t.shadowColor = "28 30% 20%";
    t.statusRunning = "168 62% 24%";
    t.statusPaused = "212 40% 36%";
    t.statusStopped = "30 8% 38%";
    t.statusPush = "34 92% 28%";
    t.statusError = "4 64% 39%";
    t.kindServer = "18 62% 38%";
    t.kindFolder = "168 45% 26%";
    t.kindGui = "336 38% 40%";
    t.kindRun = "72 38% 27%";
    t.terminal = "38 24% 91%";
    t.terminalForeground = "28 18% 14%";
    t.terminalMuted = "30 10% 36%";
    t.destructiveForeground = "40 40% 98.5%";
    return t;
}

private EngineTokens leatherDarkTokens() @safe pure {
    EngineTokens t;
    t.surface0 = "25 12% 8%";
    t.surface1 = "26 11% 11.5%";
    t.surface2 = "26 10% 16%";
    t.surface3 = "27 9% 20%";
    t.borderSubtle = "27 9% 21%";
    t.borderStrong = "28 8% 44%";
    t.toolbar1 = "26 12% 14.5%";
    t.toolbar1Border = "27 10% 24%";
    t.toolbar2 = "168 15% 13.5%";
    t.toolbar2Border = "168 16% 24%";
    t.toolbar2Accent = "163 48% 64%";
    t.toolbar3 = "214 16% 14%";
    t.toolbar3Border = "214 16% 25%";
    t.toolbar3Accent = "210 54% 74%";
    t.textPrimary = "38 25% 90%";
    t.textMuted = "34 10% 66%";
    t.copper = "22 72% 60%";
    t.copperInk = "25 30% 9%";
    t.link = "24 82% 70%";
    t.linkHover = "26 90% 80%";
    t.shadowColor = "20 40% 2%";
    t.statusRunning = "163 48% 58%";
    t.statusPaused = "210 52% 74%";
    t.statusStopped = "34 8% 64%";
    t.statusPush = "40 88% 60%";
    t.statusError = "6 78% 70%";
    t.kindServer = "22 72% 62%";
    t.kindFolder = "163 40% 58%";
    t.kindGui = "336 48% 74%";
    t.kindRun = "72 36% 62%";
    t.terminal = "24 14% 6%";
    t.terminalForeground = "38 25% 86%";
    t.terminalMuted = "34 10% 58%";
    t.destructiveForeground = "25 30% 9%";
    return t;
}

private EngineTokens paperTokens() @safe pure {
    EngineTokens t;
    t.surface0 = "0 0% 100%";
    t.surface1 = "0 0% 100%";
    t.surface2 = "0 0% 96%";
    t.surface3 = "0 0% 92%";
    t.borderSubtle = "0 0% 90%";
    t.borderStrong = "0 0% 45%";
    t.toolbar1 = "0 0% 96%";
    t.toolbar1Border = "0 0% 88%";
    t.toolbar2 = "0 0% 95%";
    t.toolbar2Border = "0 0% 86%";
    t.toolbar2Accent = "0 0% 22%";
    t.toolbar3 = "0 0% 95%";
    t.toolbar3Border = "0 0% 86%";
    t.toolbar3Accent = "0 0% 22%";
    t.textPrimary = "0 0% 9%";
    t.textMuted = "0 0% 32%";
    t.copper = "0 0% 9%";
    t.copperInk = "0 0% 98%";
    t.link = "0 0% 24%";
    t.linkHover = "0 0% 12%";
    t.shadowColor = "0 0% 20%";
    t.statusRunning = "164 62% 24%";
    t.statusPaused = "220 9% 36%";
    t.statusStopped = "0 0% 36%";
    t.statusPush = "36 90% 28%";
    t.statusError = "2 72% 40%";
    t.kindServer = "0 0% 18%";
    t.kindFolder = "0 0% 28%";
    t.kindGui = "0 0% 32%";
    t.kindRun = "0 0% 24%";
    t.terminal = "0 0% 96%";
    t.terminalForeground = "0 0% 9%";
    t.terminalMuted = "0 0% 32%";
    t.destructiveForeground = "0 0% 98%";
    return t;
}

private EngineTokens oledTokens() @safe pure {
    EngineTokens t;
    t.surface0 = "0 0% 0%";
    t.surface1 = "0 0% 6.5%";
    t.surface2 = "0 0% 10%";
    t.surface3 = "0 0% 14%";
    t.borderSubtle = "0 0% 16%";
    t.borderStrong = "0 0% 46%";
    t.toolbar1 = "0 0% 8%";
    t.toolbar1Border = "0 0% 18%";
    t.toolbar2 = "0 0% 8%";
    t.toolbar2Border = "0 0% 18%";
    t.toolbar2Accent = "0 0% 82%";
    t.toolbar3 = "0 0% 8%";
    t.toolbar3Border = "0 0% 18%";
    t.toolbar3Accent = "0 0% 80%";
    t.textPrimary = "0 0% 98%";
    t.textMuted = "0 0% 68%";
    t.copper = "0 0% 98%";
    t.copperInk = "0 0% 7%";
    t.link = "0 0% 90%";
    t.linkHover = "0 0% 100%";
    t.shadowColor = "0 0% 0%";
    t.statusRunning = "152 42% 64%";
    t.statusPaused = "220 12% 76%";
    t.statusStopped = "0 0% 68%";
    t.statusPush = "38 72% 64%";
    t.statusError = "2 74% 72%";
    t.kindServer = "0 0% 90%";
    t.kindFolder = "0 0% 74%";
    t.kindGui = "0 0% 80%";
    t.kindRun = "0 0% 70%";
    t.terminal = "0 0% 0%";
    t.terminalForeground = "0 0% 92%";
    t.terminalMuted = "0 0% 64%";
    t.destructiveForeground = "0 0% 8%";
    return t;
}

private EngineTokens dayTokens() @safe pure {
    EngineTokens t;
    t.surface0 = "220 8% 96%";
    t.surface1 = "220 10% 99%";
    t.surface2 = "220 8% 92%";
    t.surface3 = "220 7% 87%";
    t.borderSubtle = "220 6% 84%";
    t.borderStrong = "220 5% 42%";
    t.toolbar1 = "220 8% 93%";
    t.toolbar1Border = "220 6% 82%";
    t.toolbar2 = "220 7% 92.5%";
    t.toolbar2Border = "220 6% 81%";
    t.toolbar2Accent = "220 8% 24%";
    t.toolbar3 = "220 7% 92.5%";
    t.toolbar3Border = "220 6% 81%";
    t.toolbar3Accent = "220 8% 24%";
    t.textPrimary = "220 10% 12%";
    t.textMuted = "220 6% 32%";
    t.copper = "220 10% 18%";
    t.copperInk = "220 8% 97%";
    t.link = "220 10% 28%";
    t.linkHover = "220 8% 18%";
    t.shadowColor = "220 8% 18%";
    t.statusRunning = "164 62% 24%";
    t.statusPaused = "220 9% 34%";
    t.statusStopped = "220 4% 36%";
    t.statusPush = "36 90% 28%";
    t.statusError = "2 72% 40%";
    t.kindServer = "220 8% 22%";
    t.kindFolder = "220 6% 30%";
    t.kindGui = "220 6% 34%";
    t.kindRun = "220 6% 26%";
    t.terminal = "220 8% 93%";
    t.terminalForeground = "220 10% 12%";
    t.terminalMuted = "220 6% 32%";
    t.destructiveForeground = "220 8% 97%";
    return t;
}

private EngineTokens duskTokens() @safe pure {
    EngineTokens t;
    t.surface0 = "220 6% 10%";
    t.surface1 = "220 5% 13.5%";
    t.surface2 = "220 5% 17%";
    t.surface3 = "220 4% 21%";
    t.borderSubtle = "220 4% 23%";
    t.borderStrong = "220 4% 48%";
    t.toolbar1 = "220 5% 14%";
    t.toolbar1Border = "220 4% 24%";
    t.toolbar2 = "220 5% 14%";
    t.toolbar2Border = "220 4% 24%";
    t.toolbar2Accent = "220 6% 82%";
    t.toolbar3 = "220 5% 14%";
    t.toolbar3Border = "220 4% 24%";
    t.toolbar3Accent = "220 6% 80%";
    t.textPrimary = "220 8% 94%";
    t.textMuted = "220 5% 72%";
    t.copper = "220 6% 90%";
    t.copperInk = "220 8% 10%";
    t.link = "220 8% 86%";
    t.linkHover = "220 8% 94%";
    t.shadowColor = "220 10% 2%";
    t.statusRunning = "152 42% 64%";
    t.statusPaused = "220 12% 76%";
    t.statusStopped = "220 4% 70%";
    t.statusPush = "38 72% 64%";
    t.statusError = "2 74% 72%";
    t.kindServer = "220 6% 86%";
    t.kindFolder = "220 4% 74%";
    t.kindGui = "220 4% 80%";
    t.kindRun = "220 4% 70%";
    t.terminal = "220 6% 7%";
    t.terminalForeground = "220 6% 90%";
    t.terminalMuted = "220 4% 66%";
    t.destructiveForeground = "220 8% 10%";
    return t;
}

private EngineTokens pastelsLightTokens() @safe pure {
    EngineTokens t;
    t.surface0 = "268 42% 96%";
    t.surface1 = "270 48% 99%";
    t.surface2 = "250 34% 92%";
    t.surface3 = "250 28% 86%";
    t.borderSubtle = "260 20% 82%";
    t.borderStrong = "262 16% 42%";
    t.toolbar1 = "268 32% 93%";
    t.toolbar1Border = "268 20% 80%";
    t.toolbar2 = "168 38% 90%";
    t.toolbar2Border = "168 22% 76%";
    t.toolbar2Accent = "168 48% 24%";
    t.toolbar3 = "340 42% 93%";
    t.toolbar3Border = "340 24% 80%";
    t.toolbar3Accent = "340 46% 32%";
    t.textPrimary = "262 24% 16%";
    t.textMuted = "262 12% 32%";
    t.copper = "262 46% 40%";
    t.copperInk = "270 40% 98%";
    t.link = "262 50% 34%";
    t.linkHover = "262 54% 26%";
    t.shadowColor = "262 24% 28%";
    t.statusRunning = "164 52% 26%";
    t.statusPaused = "220 36% 36%";
    t.statusStopped = "262 8% 38%";
    t.statusPush = "36 82% 30%";
    t.statusError = "350 58% 38%";
    t.kindServer = "262 42% 36%";
    t.kindFolder = "168 42% 26%";
    t.kindGui = "330 42% 36%";
    t.kindRun = "200 40% 30%";
    t.terminal = "260 28% 94%";
    t.terminalForeground = "262 24% 16%";
    t.terminalMuted = "262 12% 34%";
    t.destructiveForeground = "270 40% 98%";
    return t;
}

private EngineTokens pastelsDarkTokens() @safe pure {
    EngineTokens t;
    t.surface0 = "262 22% 13%";
    t.surface1 = "262 18% 17%";
    t.surface2 = "262 16% 21%";
    t.surface3 = "262 14% 26%";
    t.borderSubtle = "262 12% 28%";
    t.borderStrong = "262 10% 50%";
    t.toolbar1 = "262 16% 18%";
    t.toolbar1Border = "262 12% 28%";
    t.toolbar2 = "168 18% 17%";
    t.toolbar2Border = "168 14% 28%";
    t.toolbar2Accent = "168 42% 70%";
    t.toolbar3 = "332 18% 18%";
    t.toolbar3Border = "332 14% 30%";
    t.toolbar3Accent = "332 42% 76%";
    t.textPrimary = "270 32% 94%";
    t.textMuted = "262 14% 74%";
    t.copper = "268 52% 76%";
    t.copperInk = "262 28% 14%";
    t.link = "268 58% 80%";
    t.linkHover = "268 64% 88%";
    t.shadowColor = "262 30% 6%";
    t.statusRunning = "158 40% 66%";
    t.statusPaused = "220 28% 76%";
    t.statusStopped = "262 8% 70%";
    t.statusPush = "36 70% 66%";
    t.statusError = "350 62% 74%";
    t.kindServer = "268 40% 78%";
    t.kindFolder = "168 36% 68%";
    t.kindGui = "330 40% 76%";
    t.kindRun = "200 36% 72%";
    t.terminal = "262 20% 9%";
    t.terminalForeground = "270 24% 90%";
    t.terminalMuted = "262 12% 68%";
    t.destructiveForeground = "262 24% 12%";
    return t;
}

private string hexOf(string triplet) @safe pure {
    return hslToHex(parseHsl(triplet));
}

private PresetTheme makeLeather(string id, EngineScheme scheme, string blurb, EngineTokens tokens) @safe pure {
    string[] colors = [hexOf(tokens.surface0), hexOf(tokens.copper)];
    ThemeDocument doc;
    doc.themeEngine = 1;
    doc.name = "Leather";
    doc.scheme = scheme;
    doc.blurb = blurb;
    doc.recipe = ThemeRecipe(true, ThemePattern.groundAccent, colors, ["Ground", "Accent"]);
    doc.authoredColors = colors;
    doc.tokens = tokens;
    return PresetTheme(id, doc);
}

private PresetTheme makeTuned(
    string id,
    string name,
    EngineScheme scheme,
    string blurb,
    EngineTokens tokens,
    ThemePattern pattern,
    string[] colors,
    string[] labels
) @safe pure {
    ThemeDocument doc;
    doc.themeEngine = 1;
    doc.name = name;
    doc.scheme = scheme;
    doc.blurb = blurb;
    doc.recipe = ThemeRecipe(true, pattern, colors, labels);
    doc.authoredColors = colors;
    doc.tokens = tokens;
    return PresetTheme(id, doc);
}

PresetTheme[] allPresets() @safe pure {
    auto ll = leatherLightTokens();
    auto ld = leatherDarkTokens();
    auto p = paperTokens();
    auto o = oledTokens();
    auto d = dayTokens();
    auto dk = duskTokens();
    auto pl = pastelsLightTokens();
    auto pd = pastelsDarkTokens();

    return [
        makeLeather("leather-light", EngineScheme.light, "Parchment and copper. Warm, like leather.", ll),
        makeLeather("leather-dark", EngineScheme.dark, "Walnut and copper. Warm, like leather.", ld),
        makeTuned("paper", "Paper", EngineScheme.light, "White. The accent can change. The ground stays white.", p, ThemePattern.accent, [hexOf(p.copper)], ["Accent"]),
        makeTuned("oled", "OLED", EngineScheme.dark, "True black. The accent can change. The ground stays black.", o, ThemePattern.accent, [hexOf(o.copper)], ["Accent"]),
        makeTuned("day", "Day", EngineScheme.light, "A cool near-neutral paper. A tint shifts its hue without making it a colored theme.", d, ThemePattern.tint, [hexOf(d.surface0)], ["Tint"]),
        makeTuned("dusk", "Dusk", EngineScheme.dark, "A cool near-neutral charcoal. A tint shifts its hue. It is not brown.", dk, ThemePattern.tint, [hexOf(dk.surface0)], ["Tint"]),
        makeTuned("pastels-light", "Pastels", EngineScheme.light, "Lilac, mint, and blush. Soft grounds, deeper accents.", pl, ThemePattern.pastelTrio, [hexOf(pl.surface0), hexOf(pl.toolbar2), hexOf(pl.toolbar3)], ["Lilac", "Mint", "Blush"]),
        makeTuned("pastels-dark", "Pastels", EngineScheme.dark, "The same lilac, mint, and blush, on a soft dark ground.", pd, ThemePattern.pastelTrio, [hexOf(pd.surface0), hexOf(pd.toolbar2), hexOf(pd.toolbar3)], ["Lilac", "Mint", "Blush"]),
    ];
}

PresetTheme[] presetsForScheme(EngineScheme scheme) @safe pure {
    PresetTheme[] outList;
    foreach (p; allPresets()) {
        if (p.doc.scheme == scheme) outList ~= p;
    }
    return outList;
}

bool presetById(string id, out PresetTheme found) @safe pure {
    foreach (p; allPresets()) {
        if (p.id == id) {
            found = p;
            return true;
        }
    }
    return false;
}

unittest {
    auto presets = allPresets();
    assert(presets.length == 8);
    foreach (p; presets) {
        assert(contrastIssues(p.doc.tokens).length == 0, "Contrast issue in preset " ~ p.id);
    }
}
