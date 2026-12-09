module theme_engine.dui_adapter;

import dew.display_list : ColorRgba;
import dui.app : DuiApp;
import dui.theme;
import theme_engine.color;
import theme_engine.document;
import theme_engine.presets;
import theme_engine.tokens;

/**
 * Converts HCI-Nerdz theme-engine tokens into `dui.theme.ThemeColors`
 * matching `src/kits/dui.ts` and `src/components.ts`.
 */
ThemeColors toDuiColors(const ref EngineTokens tokens, EngineScheme scheme) @safe pure {
    ThemeColors c;
    c.windowBackground = tripletToColorRgba(tokens.surface0);
    c.controlBackground = tripletToColorRgba(tokens.surface1);
    c.groupedBackground = tripletToColorRgba(tokens.surface2);
    c.sidebarBackground = tripletToColorRgba(tokens.surface2);
    c.toolbarBackground = tripletToColorRgba(tokens.toolbar1);
    c.label = tripletToColorRgba(tokens.textPrimary);
    c.secondaryLabel = tripletToColorRgba(tokens.textMuted);
    c.tertiaryLabel = tripletToColorRgba(tokens.textMuted);
    c.quaternaryLabel = tripletToColorRgba(tokens.textMuted);
    c.separator = tripletToColorRgba(tokens.borderSubtle);
    c.accent = tripletToColorRgba(tokens.copper);
    c.accentPressed = tripletToColorRgba(tokens.linkHover);
    c.onAccent = tripletToColorRgba(tokens.copperInk);
    c.controlBorder = tripletToColorRgba(tokens.borderStrong);
    c.focusRing = tripletToColorRgba(tokens.copper);
    c.destructive = tripletToColorRgba(tokens.statusError);
    c.onDestructive = tripletToColorRgba(tokens.destructiveForeground);
    c.textFieldBackground = tripletToColorRgba(tokens.surface1);
    c.searchFieldBackground = tripletToColorRgba(tokens.surface1);
    c.selectedContentBackground = tripletToColorRgba(tokens.surface3);
    c.selectedText = tripletToColorRgba(tokens.textPrimary);
    c.checkboxStroke = tripletToColorRgba(tokens.borderStrong);
    c.checkboxFill = tripletToColorRgba(tokens.copper);
    c.switchTrackOff = tripletToColorRgba(tokens.surface3);
    c.switchTrackOn = tripletToColorRgba(tokens.copper);
    c.switchThumb = tripletToColorRgba(tokens.copperInk);

    c.cardBackground = tripletToColorRgba(tokens.surface1);
    c.cardBorder = tripletToColorRgba(tokens.borderSubtle);
    c.popoverBackground = tripletToColorRgba(tokens.surface1);
    c.mutedBackground = tripletToColorRgba(tokens.surface2);
    c.hoverBackground = tripletToColorRgba(tokens.surface2);
    c.pressedBackground = tripletToColorRgba(tokens.surface3);
    c.disabledBackground = tripletToColorRgba(tokens.surface2);
    c.disabledLabel = tripletToColorRgba(tokens.textMuted);
    c.success = tripletToColorRgba(tokens.statusRunning);
    c.warning = tripletToColorRgba(tokens.statusPush);
    c.backdrop = hslToColorRgba(parseHsl(tokens.shadowColor), scheme == EngineScheme.dark ? 150 : 110);
    c.link = tripletToColorRgba(tokens.link);
    c.highlightTint = hslToColorRgba(parseHsl(tokens.copper), scheme == EngineScheme.dark ? 36 : 28);
    return c;
}

ThemeTokens toDuiTokens(const ref EngineTokens tokens, EngineScheme scheme, ThemeMetrics metrics = ThemeMetrics.init) @safe pure {
    ThemeTokens out_;
    out_.colors = toDuiColors(tokens, scheme);
    out_.metrics = metrics;
    return out_;
}

/**
 * Detects the host OS color scheme (`ThemeMode.light` or `ThemeMode.dark`).
 */
ThemeMode detectSystemThemeMode() @trusted {
    version (Windows) {
        import core.sys.windows.windows;

        enum RRF_RT_REG_DWORD = 0x00000010u;
        DWORD val = 0;
        DWORD sz = DWORD.sizeof;
        auto status = RegGetValueW(
            HKEY_CURRENT_USER,
            "Software\\Microsoft\\Windows\\CurrentVersion\\Themes\\Personalize"w.ptr,
            "AppsUseLightTheme"w.ptr,
            RRF_RT_REG_DWORD,
            null,
            &val,
            &sz
        );
        if (status == ERROR_SUCCESS) {
            return val == 0 ? ThemeMode.dark : ThemeMode.light;
        }
        return ThemeMode.dark;
    } else version (OSX) {
        import std.process : execute;
        import std.string : strip, toLower;

        try {
            auto res = execute(["defaults", "read", "-g", "AppleInterfaceStyle"]);
            if (res.status == 0 && res.output.strip.toLower == "dark") {
                return ThemeMode.dark;
            }
            return ThemeMode.light;
        } catch (Exception) {
            return ThemeMode.dark;
        }
    } else {
        return ThemeMode.dark;
    }
}

/**
 * Runtime theme-engine controller that pairs a light ThemeDocument and a dark
 * ThemeDocument, smoothly interpolates transitions, and projects directly onto `DuiApp.theme`.
 */
struct ThemeEngineController {
    ThemeDocument lightDoc;
    ThemeDocument darkDoc;
    string lightPresetId = "day";
    string darkPresetId = "dusk";
    ThemeMode mode = ThemeMode.dark;
    EngineTokens currentEngine;
    ThemeTokens current;
    bool animating = false;
    bool manualOverride = false;

    private ThemeTokens _from;
    private ThemeTokens _to;
    private float _progress = 1f;
    private float _durationMs = 200f;

    void initDefaults(ThemeMode initialMode = ThemeMode.dark, string lightId = "day", string darkId = "dusk") @safe pure {
        PresetTheme lp;
        if (!presetById(lightId, lp) || lp.doc.scheme != EngineScheme.light) {
            presetById(DEFAULT_LIGHT_ID, lp);
        }
        PresetTheme dp;
        if (!presetById(darkId, dp) || dp.doc.scheme != EngineScheme.dark) {
            presetById(DEFAULT_DARK_ID, dp);
        }

        lightDoc = lp.doc;
        lightPresetId = lp.id;
        darkDoc = dp.doc;
        darkPresetId = dp.id;
        manualOverride = false;
        reset(initialMode);
    }

    void reset(ThemeMode m) @safe pure {
        mode = m;
        const doc = m == ThemeMode.dark ? darkDoc : lightDoc;
        const scheme = m == ThemeMode.dark ? EngineScheme.dark : EngineScheme.light;
        currentEngine = resolveTheme(doc);
        current = toDuiTokens(currentEngine, scheme);
        animating = false;
        _progress = 1f;
    }

    bool setLightPreset(string id, float durationMs = 200f) @safe pure {
        PresetTheme p;
        if (!presetById(id, p) || p.doc.scheme != EngineScheme.light) return false;
        lightDoc = p.doc;
        lightPresetId = p.id;
        if (mode == ThemeMode.light) {
            transitionToActive(durationMs);
        }
        return true;
    }

    bool setDarkPreset(string id, float durationMs = 200f) @safe pure {
        PresetTheme p;
        if (!presetById(id, p) || p.doc.scheme != EngineScheme.dark) return false;
        darkDoc = p.doc;
        darkPresetId = p.id;
        if (mode == ThemeMode.dark) {
            transitionToActive(durationMs);
        }
        return true;
    }

    void setMode(ThemeMode m, float durationMs = 200f, bool isManual = true) @safe pure {
        manualOverride = isManual;
        if (m == mode && !animating) return;
        mode = m;
        transitionToActive(durationMs);
    }

    void toggleMode(float durationMs = 200f) @safe pure {
        setMode(mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark, durationMs, true);
    }

    /// OS theme changes clear any manual override per ux-defaults.
    void onSystemThemeChanged(ThemeMode m, float durationMs = 200f) @safe pure {
        manualOverride = false;
        if (m == mode && !animating) return;
        mode = m;
        transitionToActive(durationMs);
    }

    private void transitionToActive(float durationMs) @safe pure {
        const doc = mode == ThemeMode.dark ? darkDoc : lightDoc;
        const scheme = mode == ThemeMode.dark ? EngineScheme.dark : EngineScheme.light;
        currentEngine = resolveTheme(doc);
        _from = current;
        _to = toDuiTokens(currentEngine, scheme);
        _durationMs = durationMs > 0 ? durationMs : 200f;
        _progress = 0f;
        animating = true;
    }

    void tick(float dtMs) @safe @nogc nothrow {
        if (!animating) return;
        _progress += dtMs / _durationMs;
        if (_progress >= 1f) {
            _progress = 1f;
            animating = false;
            current = _to;
            return;
        }
        current = lerpThemeTokens(_from, _to, _progress);
    }

    void applyTo(ref DuiApp app) @safe @nogc nothrow {
        app.theme.mode = mode;
        app.theme.current = current;
        app.theme.animating = false;
    }
}

unittest {
    import dew;
    import dui;

    ThemeEngineController ctrl;
    ctrl.initDefaults(ThemeMode.light, "day", "dusk");
    assert(ctrl.lightPresetId == "day");
    assert(ctrl.darkPresetId == "dusk");
    assert(ctrl.current.colors.windowBackground.r > 230);

    ctrl.setMode(ThemeMode.dark, 200f);
    ctrl.tick(100f);
    assert(ctrl.animating);
    ctrl.tick(120f);
    assert(!ctrl.animating);
    assert(ctrl.current.colors.windowBackground.r < 40);

    assert(ctrl.setDarkPreset("oled", 100f));
    ctrl.tick(120f);
    assert(ctrl.current.colors.windowBackground.r == 0);

    DuiApp app;
    app.init((ref UiBuilder ui) {
        return Card(Label("Theme Engine OK", LabelStyle.title3));
    }, new SoftwareBackend(320, 200));
    ctrl.applyTo(app);
    app.dew.resize(320, 200);
    app.frame();
    assert(app.dew.list.cmds.length > 0);
}
