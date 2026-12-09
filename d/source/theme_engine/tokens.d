module theme_engine.tokens;

import theme_engine.color;

enum EngineScheme {
    light,
    dark,
}

struct EngineTokens {
    string surface0;
    string surface1;
    string surface2;
    string surface3;
    string borderSubtle;
    string borderStrong;
    string toolbar1;
    string toolbar1Border;
    string toolbar2;
    string toolbar2Border;
    string toolbar2Accent;
    string toolbar3;
    string toolbar3Border;
    string toolbar3Accent;
    string textPrimary;
    string textMuted;
    string copper;
    string copperInk;
    string link;
    string linkHover;
    string shadowColor;
    string statusRunning;
    string statusPaused;
    string statusStopped;
    string statusPush;
    string statusError;
    string kindServer;
    string kindFolder;
    string kindGui;
    string kindRun;
    string terminal;
    string terminalForeground;
    string terminalMuted;
    string destructiveForeground;
}

immutable string[34] TOKEN_KEYS = [
    "surface0", "surface1", "surface2", "surface3",
    "borderSubtle", "borderStrong",
    "toolbar1", "toolbar1Border", "toolbar2", "toolbar2Border", "toolbar2Accent",
    "toolbar3", "toolbar3Border", "toolbar3Accent",
    "textPrimary", "textMuted", "copper", "copperInk", "link", "linkHover", "shadowColor",
    "statusRunning", "statusPaused", "statusStopped", "statusPush", "statusError",
    "kindServer", "kindFolder", "kindGui", "kindRun",
    "terminal", "terminalForeground", "terminalMuted", "destructiveForeground",
];

string getToken(const ref EngineTokens t, string key) @safe pure nothrow {
    switch (key) {
        case "surface0": return t.surface0;
        case "surface1": return t.surface1;
        case "surface2": return t.surface2;
        case "surface3": return t.surface3;
        case "borderSubtle": return t.borderSubtle;
        case "borderStrong": return t.borderStrong;
        case "toolbar1": return t.toolbar1;
        case "toolbar1Border": return t.toolbar1Border;
        case "toolbar2": return t.toolbar2;
        case "toolbar2Border": return t.toolbar2Border;
        case "toolbar2Accent": return t.toolbar2Accent;
        case "toolbar3": return t.toolbar3;
        case "toolbar3Border": return t.toolbar3Border;
        case "toolbar3Accent": return t.toolbar3Accent;
        case "textPrimary": return t.textPrimary;
        case "textMuted": return t.textMuted;
        case "copper": return t.copper;
        case "copperInk": return t.copperInk;
        case "link": return t.link;
        case "linkHover": return t.linkHover;
        case "shadowColor": return t.shadowColor;
        case "statusRunning": return t.statusRunning;
        case "statusPaused": return t.statusPaused;
        case "statusStopped": return t.statusStopped;
        case "statusPush": return t.statusPush;
        case "statusError": return t.statusError;
        case "kindServer": return t.kindServer;
        case "kindFolder": return t.kindFolder;
        case "kindGui": return t.kindGui;
        case "kindRun": return t.kindRun;
        case "terminal": return t.terminal;
        case "terminalForeground": return t.terminalForeground;
        case "terminalMuted": return t.terminalMuted;
        case "destructiveForeground": return t.destructiveForeground;
        default: return "";
    }
}

bool setToken(ref EngineTokens t, string key, string val) @safe pure nothrow {
    switch (key) {
        case "surface0": t.surface0 = val; return true;
        case "surface1": t.surface1 = val; return true;
        case "surface2": t.surface2 = val; return true;
        case "surface3": t.surface3 = val; return true;
        case "borderSubtle": t.borderSubtle = val; return true;
        case "borderStrong": t.borderStrong = val; return true;
        case "toolbar1": t.toolbar1 = val; return true;
        case "toolbar1Border": t.toolbar1Border = val; return true;
        case "toolbar2": t.toolbar2 = val; return true;
        case "toolbar2Border": t.toolbar2Border = val; return true;
        case "toolbar2Accent": t.toolbar2Accent = val; return true;
        case "toolbar3": t.toolbar3 = val; return true;
        case "toolbar3Border": t.toolbar3Border = val; return true;
        case "toolbar3Accent": t.toolbar3Accent = val; return true;
        case "textPrimary": t.textPrimary = val; return true;
        case "textMuted": t.textMuted = val; return true;
        case "copper": t.copper = val; return true;
        case "copperInk": t.copperInk = val; return true;
        case "link": t.link = val; return true;
        case "linkHover": t.linkHover = val; return true;
        case "shadowColor": t.shadowColor = val; return true;
        case "statusRunning": t.statusRunning = val; return true;
        case "statusPaused": t.statusPaused = val; return true;
        case "statusStopped": t.statusStopped = val; return true;
        case "statusPush": t.statusPush = val; return true;
        case "statusError": t.statusError = val; return true;
        case "kindServer": t.kindServer = val; return true;
        case "kindFolder": t.kindFolder = val; return true;
        case "kindGui": t.kindGui = val; return true;
        case "kindRun": t.kindRun = val; return true;
        case "terminal": t.terminal = val; return true;
        case "terminalForeground": t.terminalForeground = val; return true;
        case "terminalMuted": t.terminalMuted = val; return true;
        case "destructiveForeground": t.destructiveForeground = val; return true;
        default: return false;
    }
}

struct ContrastIssue {
    string pair;
    double ratio = 0.0;
    double minimum = 0.0;
}

private void checkPair(const ref EngineTokens tokens, string ink, string surface, double minimum, ref ContrastIssue[] issues) @safe pure {
    double ratio = contrastRatio(parseHsl(getToken(tokens, ink)), parseHsl(getToken(tokens, surface)));
    if (ratio + 0.01 < minimum) {
        issues ~= ContrastIssue(ink ~ " on " ~ surface, ratio, minimum);
    }
}

ContrastIssue[] contrastIssues(const ref EngineTokens tokens) @safe pure {
    ContrastIssue[] issues;
    checkPair(tokens, "textPrimary", "surface0", 4.5, issues);
    checkPair(tokens, "textPrimary", "surface1", 4.5, issues);
    checkPair(tokens, "textPrimary", "surface2", 4.5, issues);
    checkPair(tokens, "textMuted", "surface0", 4.5, issues);
    checkPair(tokens, "textMuted", "surface1", 4.5, issues);
    checkPair(tokens, "textMuted", "surface2", 4.5, issues);
    checkPair(tokens, "borderStrong", "surface0", 3.0, issues);
    checkPair(tokens, "copperInk", "copper", 4.5, issues);
    checkPair(tokens, "link", "surface0", 4.5, issues);
    checkPair(tokens, "statusRunning", "surface0", 4.5, issues);
    checkPair(tokens, "statusPaused", "surface0", 4.5, issues);
    checkPair(tokens, "statusStopped", "surface0", 4.5, issues);
    checkPair(tokens, "statusPush", "surface0", 4.5, issues);
    checkPair(tokens, "statusError", "surface0", 4.5, issues);
    checkPair(tokens, "kindServer", "surface0", 4.5, issues);
    checkPair(tokens, "kindFolder", "surface0", 4.5, issues);
    checkPair(tokens, "kindGui", "surface0", 4.5, issues);
    checkPair(tokens, "kindRun", "surface0", 4.5, issues);
    checkPair(tokens, "toolbar2Accent", "toolbar2", 4.5, issues);
    checkPair(tokens, "toolbar3Accent", "toolbar3", 4.5, issues);
    checkPair(tokens, "terminalForeground", "terminal", 4.5, issues);
    checkPair(tokens, "destructiveForeground", "statusError", 4.5, issues);
    return issues;
}
