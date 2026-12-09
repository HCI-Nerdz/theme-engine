module theme_engine.recipe;

import std.algorithm : canFind, max, min;
import std.math : abs;
import theme_engine.color;
import theme_engine.tokens;

enum SoloPattern {
    neutral,
    tinted,
    monochrome,
    analogous,
    complementary,
    split,
    triadic,
}

enum DuoPattern {
    groundAccent,
    splitRoles,
    trade,
    duotone,
}

enum ThemePattern {
    neutral,
    tinted,
    monochrome,
    analogous,
    complementary,
    split,
    triadic,
    groundAccent,
    splitRoles,
    trade,
    duotone,
    tint,
    accent,
    pastelTrio,
}

string patternId(ThemePattern p) @safe @nogc pure nothrow {
    final switch (p) {
        case ThemePattern.neutral: return "neutral";
        case ThemePattern.tinted: return "tinted";
        case ThemePattern.monochrome: return "monochrome";
        case ThemePattern.analogous: return "analogous";
        case ThemePattern.complementary: return "complementary";
        case ThemePattern.split: return "split";
        case ThemePattern.triadic: return "triadic";
        case ThemePattern.groundAccent: return "ground-accent";
        case ThemePattern.splitRoles: return "split-roles";
        case ThemePattern.trade: return "trade";
        case ThemePattern.duotone: return "duotone";
        case ThemePattern.tint: return "tint";
        case ThemePattern.accent: return "accent";
        case ThemePattern.pastelTrio: return "pastel-trio";
    }
}

bool tryParsePattern(string s, out ThemePattern p) @safe @nogc pure nothrow {
    switch (s) {
        case "neutral": p = ThemePattern.neutral; return true;
        case "tinted": p = ThemePattern.tinted; return true;
        case "monochrome": p = ThemePattern.monochrome; return true;
        case "analogous": p = ThemePattern.analogous; return true;
        case "complementary": p = ThemePattern.complementary; return true;
        case "split": p = ThemePattern.split; return true;
        case "triadic": p = ThemePattern.triadic; return true;
        case "ground-accent": p = ThemePattern.groundAccent; return true;
        case "split-roles": p = ThemePattern.splitRoles; return true;
        case "trade": p = ThemePattern.trade; return true;
        case "duotone": p = ThemePattern.duotone; return true;
        case "tint": p = ThemePattern.tint; return true;
        case "accent": p = ThemePattern.accent; return true;
        case "pastel-trio": p = ThemePattern.pastelTrio; return true;
        default: return false;
    }
}

bool isSoloPattern(ThemePattern p) @safe @nogc pure nothrow {
    return p >= ThemePattern.neutral && p <= ThemePattern.triadic;
}

bool isDuoPattern(ThemePattern p) @safe @nogc pure nothrow {
    return p >= ThemePattern.groundAccent && p <= ThemePattern.duotone;
}

size_t patternSlots(ThemePattern p) @safe @nogc pure nothrow {
    if (p == ThemePattern.pastelTrio) return 3;
    if (isDuoPattern(p)) return 2;
    return 1;
}

size_t patternSlots(string pattern) @safe @nogc pure nothrow {
    ThemePattern p;
    if (!tryParsePattern(pattern, p)) return 0;
    return patternSlots(p);
}

private struct Roles {
    double groundH = 0;
    double groundS = 0;
    double accentH = 0;
    double accentS = 0;
    double toolbar2H = 0;
    double toolbar3H = 0;
    double linkH = 0;
    double kindFolderH = 0;
    double kindGuiH = 0;
    double kindRunH = 0;
    bool monochrome = false;
}

private Roles grayRoles() @safe @nogc pure nothrow {
    Roles r;
    r.monochrome = true;
    return r;
}

private Roles soloRoles(SoloPattern pattern, Hsl seed) @safe @nogc pure nothrow {
    if (seed.s < 8.0) return grayRoles();
    double h = seed.h;
    double accentS = clampVal(seed.s, 42.0, 78.0);
    Roles r;
    r.accentH = h;
    r.accentS = accentS;
    r.linkH = h;
    r.kindFolderH = wrapHue(h + 150.0);
    r.kindGuiH = wrapHue(h + 210.0);
    r.kindRunH = wrapHue(h + 80.0);

    final switch (pattern) {
        case SoloPattern.neutral:
            r.groundH = 0; r.groundS = 0; r.toolbar2H = 0; r.toolbar3H = 0;
            r.kindFolderH = 0; r.kindGuiH = 0; r.kindRunH = 0;
            return r;
        case SoloPattern.tinted:
            r.groundH = h; r.groundS = 16.0;
            r.toolbar2H = wrapHue(h + 150.0); r.toolbar3H = wrapHue(h + 210.0);
            return r;
        case SoloPattern.monochrome:
            r.groundH = h; r.groundS = 18.0; r.toolbar2H = h; r.toolbar3H = h;
            r.kindFolderH = h; r.kindGuiH = h; r.kindRunH = h; r.monochrome = true;
            return r;
        case SoloPattern.analogous:
            r.groundH = wrapHue(h - 28.0); r.groundS = 14.0;
            r.toolbar2H = wrapHue(h - 24.0); r.toolbar3H = wrapHue(h + 24.0);
            r.kindFolderH = wrapHue(h - 24.0); r.kindGuiH = wrapHue(h + 24.0);
            r.kindRunH = wrapHue(h + 12.0);
            return r;
        case SoloPattern.complementary:
            r.groundH = wrapHue(h + 180.0); r.groundS = 12.0;
            r.toolbar2H = wrapHue(h + 180.0); r.toolbar3H = h;
            r.kindFolderH = wrapHue(h + 180.0); r.kindGuiH = wrapHue(h + 150.0);
            r.kindRunH = wrapHue(h + 40.0);
            return r;
        case SoloPattern.split:
            r.groundH = h; r.groundS = 10.0;
            r.toolbar2H = wrapHue(h + 150.0); r.toolbar3H = wrapHue(h + 210.0);
            r.kindFolderH = wrapHue(h + 150.0); r.kindGuiH = wrapHue(h + 210.0);
            r.kindRunH = h;
            return r;
        case SoloPattern.triadic:
            r.groundH = h; r.groundS = 10.0;
            r.toolbar2H = wrapHue(h + 120.0); r.toolbar3H = wrapHue(h + 240.0);
            r.kindFolderH = wrapHue(h + 120.0); r.kindGuiH = wrapHue(h + 240.0);
            r.kindRunH = wrapHue(h + 40.0);
            return r;
    }
}

private Roles duoRoles(DuoPattern pattern, Hsl a, Hsl b, EngineScheme mode) @safe @nogc pure nothrow {
    if (a.s < 8.0 && b.s < 8.0) return grayRoles();
    if (pattern == DuoPattern.duotone) {
        double gS = a.s < 8.0 ? 0.0 : clampVal(a.s * 0.4, 10.0, 24.0);
        double aS = b.s < 8.0 ? (a.s < 8.0 ? 0.0 : clampVal(a.s, 42.0, 78.0)) : clampVal(b.s, 42.0, 78.0);
        return Roles(a.h, gS, b.h, aS, a.h, b.h, b.h, a.h, b.h, b.h, false);
    }
    bool swap = pattern == DuoPattern.trade && mode == EngineScheme.dark;
    Hsl ground = swap ? b : a;
    Hsl accent = swap ? a : b;
    double accentS = accent.s < 8.0 ? 0.0 : clampVal(accent.s, 42.0, 78.0);
    double groundS = ground.s < 8.0 ? 0.0 : clampVal(ground.s * (pattern == DuoPattern.splitRoles ? 0.28 : 0.4), 8.0, 22.0);
    return Roles(ground.h, groundS, accent.h, accentS, ground.h, accent.h, accent.h, ground.h, accent.h, accent.h, false);
}

private void accentPair(EngineScheme mode, double h, double s, Hsl surface, out Hsl fill, out Hsl ink) @safe @nogc pure nothrow {
    Hsl[1] surfArr = [surface];
    bool isLight = mode == EngineScheme.light;
    fill = s < 5.0
        ? Hsl(h, 0.0, isLight ? 9.0 : 98.0)
        : firstPassing(Hsl(h, clampVal(s, 28.0, 78.0), isLight ? 38.0 : 66.0), surfArr[], 3.0, isLight);
    ink = inkFor(fill);
    foreach (_; 0 .. 24) {
        if (contrastRatio(ink, fill) >= 4.5) break;
        double next = fill.l + (isLight ? -3.0 : 3.0);
        if (next < 4.0 || next > 97.0) break;
        fill.l = next;
        ink = inkFor(fill);
    }
}

private Hsl textOn(Hsl start, const(Hsl)[] backgrounds, bool towardDarker) @safe @nogc pure nothrow {
    Hsl strong = firstPassing(start, backgrounds, 7.0, towardDarker);
    bool allStrong = true;
    foreach (bg; backgrounds) {
        if (contrastRatio(strong, bg) < 7.0) {
            allStrong = false;
            break;
        }
    }
    if (allStrong) return strong;
    return firstPassing(start, backgrounds, 4.5, towardDarker);
}

private double roleSat(double groundS, double hue, double groundH, EngineScheme mode) @safe @nogc pure nothrow {
    if (groundS < 1.0) return 0.0;
    if (abs(wrapHue(hue) - wrapHue(groundH)) < 1.0) {
        return mode == EngineScheme.light ? clampVal(groundS, 0.0, 24.0) : clampVal(groundS * 0.7, 0.0, 16.0);
    }
    return mode == EngineScheme.light ? 20.0 : 14.0;
}

private EngineTokens buildTokens(EngineScheme mode, Roles roles) @safe pure {
    bool light = mode == EngineScheme.light;
    double h = roles.groundH;
    double s = light ? roles.groundS : roles.groundS * 0.6;
    bool towardDarker = light;

    Hsl surface0 = Hsl(h, s, light ? 96.0 : 8.0);
    Hsl surface1 = Hsl(h, light ? min(s + 2.0, 36.0) : s, light ? 99.0 : 11.5);
    Hsl surface2 = Hsl(h, s, light ? 91.5 : 16.0);
    Hsl surface3 = Hsl(h, max(s - 2.0, 0.0), light ? 86.5 : 20.0);
    Hsl[3] panels = [surface0, surface1, surface2];
    Hsl[2] topPanels = [surface0, surface1];

    Hsl textPrimary = textOn(Hsl(h, min(s, 20.0), light ? 28.0 : 82.0), panels[], towardDarker);
    Hsl textMuted = firstPassing(Hsl(h, min(s, 12.0), light ? 58.0 : 55.0), panels[], 4.5, towardDarker);
    Hsl borderSubtle = Hsl(h, max(s - 4.0, 0.0), light ? 83.0 : 22.0);
    Hsl borderStrong = firstPassing(Hsl(h, max(s - 6.0, 0.0), light ? 68.0 : 32.0), topPanels[], 3.0, towardDarker);

    Hsl fill, ink;
    accentPair(mode, roles.accentH, roles.accentS, surface1, fill, ink);

    Hsl link = firstPassing(
        Hsl(roles.linkH, roles.accentS < 5.0 ? 0.0 : max(roles.accentS, 40.0), light ? 46.0 : 64.0),
        panels[], 4.5, towardDarker
    );
    Hsl linkHover = firstPassing(Hsl(link.h, link.s, light ? link.l - 6.0 : link.l + 6.0), panels[], 4.5, towardDarker);

    Hsl kindFn(double hue, double sat) {
        return firstPassing(Hsl(hue, sat, light ? 34.0 : 70.0), topPanels[], 4.5, towardDarker);
    }
    Hsl statusFn(double hue, double sat) {
        return firstPassing(Hsl(hue, sat, light ? 40.0 : 62.0), panels[], 4.6, towardDarker);
    }

    Hsl stopped = statusFn(h, min(s, 8.0));
    Hsl running = roles.monochrome ? statusFn(roles.accentH, roles.accentS < 5.0 ? 0.0 : 28.0) : statusFn(164.0, 52.0);
    Hsl paused = roles.monochrome ? statusFn(roles.accentH, roles.accentS < 5.0 ? 0.0 : 14.0) : statusFn(212.0, 40.0);
    Hsl push = roles.monochrome ? statusFn(roles.accentH, roles.accentS < 5.0 ? 0.0 : 36.0) : statusFn(36.0, 84.0);
    Hsl error = roles.monochrome ? statusFn(roles.accentH, roles.accentS < 5.0 ? 0.0 : 42.0) : statusFn(4.0, 64.0);

    Hsl barFn(double hue, double l) {
        return Hsl(hue, roleSat(roles.groundS, hue, h, mode), l);
    }
    Hsl toolbar1 = barFn(h, light ? 89.5 : 14.5);
    Hsl toolbar2 = barFn(roles.toolbar2H, light ? 90.5 : 13.5);
    Hsl toolbar3 = barFn(roles.toolbar3H, light ? 91.5 : 14.0);
    Hsl barEdge(Hsl barColor, double delta) {
        return Hsl(barColor.h, barColor.s, clampVal(barColor.l + (light ? -delta : delta), 0.0, 100.0));
    }
    Hsl barAccent(double hue, Hsl barColor) {
        Hsl[1] bc = [barColor];
        return firstPassing(
            Hsl(hue, roles.groundS < 1.0 && roles.accentS < 5.0 ? 0.0 : (light ? 46.0 : 42.0), light ? 36.0 : 68.0),
            bc[], 4.5, towardDarker
        );
    }

    Hsl terminal = light ? surface2 : Hsl(h, s * 0.8, max(0.0, surface0.l - 2.0));
    Hsl[1] termArr = [terminal];
    Hsl terminalForeground = textOn(textPrimary, termArr[], towardDarker);
    Hsl terminalMuted = firstPassing(textMuted, termArr[], 4.5, towardDarker);

    EngineTokens res;
    res.surface0 = fmtHsl(surface0);
    res.surface1 = fmtHsl(surface1);
    res.surface2 = fmtHsl(surface2);
    res.surface3 = fmtHsl(surface3);
    res.borderSubtle = fmtHsl(borderSubtle);
    res.borderStrong = fmtHsl(borderStrong);
    res.toolbar1 = fmtHsl(toolbar1);
    res.toolbar1Border = fmtHsl(barEdge(toolbar1, 8.0));
    res.toolbar2 = fmtHsl(toolbar2);
    res.toolbar2Border = fmtHsl(barEdge(toolbar2, 8.0));
    res.toolbar2Accent = fmtHsl(barAccent(roles.toolbar2H, toolbar2));
    res.toolbar3 = fmtHsl(toolbar3);
    res.toolbar3Border = fmtHsl(barEdge(toolbar3, 8.0));
    res.toolbar3Accent = fmtHsl(barAccent(roles.toolbar3H, toolbar3));
    res.textPrimary = fmtHsl(textPrimary);
    res.textMuted = fmtHsl(textMuted);
    res.copper = fmtHsl(fill);
    res.copperInk = fmtHsl(ink);
    res.link = fmtHsl(link);
    res.linkHover = fmtHsl(linkHover);
    res.shadowColor = fmtHsl(Hsl(h, light ? 18.0 : 30.0, light ? 20.0 : 2.0));
    res.statusRunning = fmtHsl(running);
    res.statusPaused = fmtHsl(paused);
    res.statusStopped = fmtHsl(stopped);
    res.statusPush = fmtHsl(push);
    res.statusError = fmtHsl(error);
    res.kindServer = fmtHsl(kindFn(roles.accentH, roles.accentS < 5.0 ? 0.0 : roles.accentS));
    res.kindFolder = fmtHsl(kindFn(roles.kindFolderH, roles.groundS < 1.0 ? 0.0 : 40.0));
    res.kindGui = fmtHsl(kindFn(roles.kindGuiH, roles.groundS < 1.0 ? 0.0 : 38.0));
    res.kindRun = fmtHsl(kindFn(roles.kindRunH, roles.groundS < 1.0 ? 0.0 : 36.0));
    res.terminal = fmtHsl(terminal);
    res.terminalForeground = fmtHsl(terminalForeground);
    res.terminalMuted = fmtHsl(terminalMuted);
    res.destructiveForeground = fmtHsl(inkFor(error));
    return res;
}

struct GeneratedModes {
    bool valid = false;
    EngineTokens light;
    EngineTokens dark;
}

GeneratedModes generateSolo(SoloPattern pattern, string hex) @safe pure {
    Hsl seed;
    GeneratedModes res;
    if (!tryParseHex(hex, seed)) return res;
    Roles roles = soloRoles(pattern, seed);
    res.valid = true;
    res.light = buildTokens(EngineScheme.light, roles);
    res.dark = buildTokens(EngineScheme.dark, roles);
    return res;
}

GeneratedModes generateDuo(DuoPattern pattern, string groundHex, string accentHex) @safe pure {
    Hsl a, b;
    GeneratedModes res;
    if (!tryParseHex(groundHex, a) || !tryParseHex(accentHex, b)) return res;
    res.valid = true;
    res.light = buildTokens(EngineScheme.light, duoRoles(pattern, a, b, EngineScheme.light));
    res.dark = buildTokens(EngineScheme.dark, duoRoles(pattern, a, b, EngineScheme.dark));
    return res;
}

bool paintScheme(EngineScheme scheme, ThemePattern pattern, const(string)[] colors, out EngineTokens result) @safe pure {
    if (isSoloPattern(pattern)) {
        if (colors.length < 1) return false;
        auto both = generateSolo(cast(SoloPattern)(pattern - ThemePattern.neutral), colors[0]);
        if (!both.valid) return false;
        result = scheme == EngineScheme.light ? both.light : both.dark;
        return true;
    }
    if (isDuoPattern(pattern)) {
        if (colors.length < 2) return false;
        auto both = generateDuo(cast(DuoPattern)(pattern - ThemePattern.groundAccent), colors[0], colors[1]);
        if (!both.valid) return false;
        result = scheme == EngineScheme.light ? both.light : both.dark;
        return true;
    }
    return false;
}

private immutable string[5] STATUS_KEYS = ["statusRunning", "statusPaused", "statusStopped", "statusPush", "statusError"];
private immutable string[4] MINT_KEYS = ["toolbar2", "toolbar2Border", "toolbar2Accent", "kindFolder"];
private immutable string[4] BLUSH_KEYS = ["toolbar3", "toolbar3Border", "toolbar3Accent", "kindGui"];

bool shiftHues(const ref EngineTokens tokens, string fromHex, string toHex, const(string)[] keys, out EngineTokens next) @safe pure {
    Hsl from, to;
    if (!tryParseHex(fromHex, from) || !tryParseHex(toHex, to)) return false;
    next = tokens;
    double delta = wrapHue(to.h - from.h);
    if (delta == 0.0) return true;
    foreach (key; keys) {
        Hsl hsl = parseHsl(getToken(tokens, key));
        if (hsl.s < 1.0) continue;
        setToken(next, key, fmtHsl(Hsl(hsl.h + delta, hsl.s, hsl.l)));
    }
    return true;
}

bool applyTint(const ref EngineTokens tokens, string fromHex, string toHex, out EngineTokens next) @safe pure {
    string[] keys;
    foreach (key; TOKEN_KEYS) {
        if (!STATUS_KEYS[].canFind(key)) keys ~= key;
    }
    return shiftHues(tokens, fromHex, toHex, keys, next);
}

bool applyPastelTrio(const ref EngineTokens tokens, const(string)[] from, const(string)[] to, out EngineTokens next) @safe pure {
    if (from.length < 3 || to.length < 3) return false;
    string[] groundKeys;
    foreach (key; TOKEN_KEYS) {
        if (!MINT_KEYS[].canFind(key) && !BLUSH_KEYS[].canFind(key) && !STATUS_KEYS[].canFind(key)) {
            groundKeys ~= key;
        }
    }
    EngineTokens ground, mintPaint, blushPaint;
    if (!shiftHues(tokens, from[0], to[0], groundKeys, ground)) return false;
    if (!shiftHues(tokens, from[1], to[1], MINT_KEYS[], mintPaint)) return false;
    if (!shiftHues(tokens, from[2], to[2], BLUSH_KEYS[], blushPaint)) return false;
    next = ground;
    foreach (key; MINT_KEYS) setToken(next, key, getToken(mintPaint, key));
    foreach (key; BLUSH_KEYS) setToken(next, key, getToken(blushPaint, key));
    return true;
}

EngineTokens recolorPrimary(const ref EngineTokens tokens, string hex, EngineScheme mode) @safe pure {
    Hsl seed;
    if (!tryParseHex(hex, seed)) return tokens;
    Hsl s0 = parseHsl(tokens.surface0);
    Hsl s1 = parseHsl(tokens.surface1);
    Hsl s2 = parseHsl(tokens.surface2);
    double sat = seed.s < 8.0 ? 0.0 : clampVal(seed.s, 35.0, 80.0);
    Hsl fill, ink;
    accentPair(mode, seed.h, sat, s1, fill, ink);
    bool towardDarker = mode == EngineScheme.light;
    Hsl[3] panels = [s0, s1, s2];
    Hsl[2] topPanels = [s0, s1];
    Hsl link = firstPassing(
        Hsl(seed.h, sat == 0.0 ? 0.0 : max(sat, 40.0), mode == EngineScheme.light ? 46.0 : 64.0),
        panels[], 4.5, towardDarker
    );
    Hsl linkHover = firstPassing(Hsl(link.h, link.s, mode == EngineScheme.light ? link.l - 6.0 : link.l + 6.0), panels[], 4.5, towardDarker);
    Hsl kindServer = firstPassing(fill, topPanels[], 4.5, towardDarker);

    EngineTokens res = tokens;
    res.copper = fmtHsl(fill);
    res.copperInk = fmtHsl(ink);
    res.link = fmtHsl(link);
    res.linkHover = fmtHsl(linkHover);
    res.kindServer = fmtHsl(kindServer);
    return res;
}

unittest {
    auto solo = generateSolo(SoloPattern.neutral, "#3b82f6");
    assert(solo.valid);
    assert(contrastIssues(solo.light).length == 0);
    assert(contrastIssues(solo.dark).length == 0);

    auto duo = generateDuo(DuoPattern.groundAccent, "#16120f", "#d39a62");
    assert(duo.valid);
    assert(contrastIssues(duo.light).length == 0);
    assert(contrastIssues(duo.dark).length == 0);
}
