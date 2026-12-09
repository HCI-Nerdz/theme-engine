module theme_engine.document;

import std.json : JSONType, JSONValue, parseJSON;
import std.string : strip, toLower;
import theme_engine.color;
import theme_engine.recipe;
import theme_engine.tokens;

struct ThemeRecipe {
    bool present = false;
    ThemePattern pattern;
    string[] colors;
    string[] labels;
}

struct ThemeDocument {
    int themeEngine = 1;
    string name;
    EngineScheme scheme = EngineScheme.dark;
    string blurb;
    ThemeRecipe recipe;
    string[] authoredColors;
    EngineTokens tokens;
}

private bool sameColors(const(string)[] a, const(string)[] b) @safe pure {
    if (a.length != b.length) return false;
    foreach (i; 0 .. a.length) {
        if (a[i].toLower != b[i].toLower) return false;
    }
    return true;
}

private bool derivedTokens(const ref ThemeDocument doc, const(string)[] colors, out EngineTokens painted) @safe pure {
    if (!doc.recipe.present) return false;
    const(string)[] authored = doc.authoredColors.length ? doc.authoredColors : doc.recipe.colors;
    if (doc.recipe.pattern == ThemePattern.tint) {
        if (authored.length < 1 || colors.length < 1) return false;
        return applyTint(doc.tokens, authored[0], colors[0], painted);
    }
    if (doc.recipe.pattern == ThemePattern.accent) {
        if (colors.length < 1 || colors[0].length == 0) return false;
        painted = recolorPrimary(doc.tokens, colors[0], doc.scheme);
        return true;
    }
    if (doc.recipe.pattern == ThemePattern.pastelTrio) {
        return applyPastelTrio(doc.tokens, authored, colors, painted);
    }
    if (isSoloPattern(doc.recipe.pattern) || isDuoPattern(doc.recipe.pattern)) {
        return paintScheme(doc.scheme, doc.recipe.pattern, colors, painted);
    }
    return false;
}

EngineTokens resolveTheme(const ref ThemeDocument doc, const(string)[] colors = null) @safe pure {
    const(string)[] rawLive = colors.length ? colors : doc.recipe.colors;
    if (doc.recipe.present && rawLive.length > 0) {
        string[] live;
        foreach (c; rawLive) live ~= c.toLower;
        const(string)[] rawAuthored = doc.authoredColors.length ? doc.authoredColors : doc.recipe.colors;
        string[] authored;
        foreach (c; rawAuthored) authored ~= c.toLower;
        if (!sameColors(live, authored)) {
            EngineTokens painted;
            if (derivedTokens(doc, live, painted)) return painted;
        }
    }
    return doc.tokens;
}

ThemeDocument withColors(ThemeDocument doc, const(string)[] colors) @safe pure {
    if (!doc.recipe.present) return doc;
    string[] next;
    foreach (c; colors) next ~= c.toLower;
    EngineTokens painted;
    if (!derivedTokens(doc, next, painted)) return doc;
    ThemeDocument res = doc;
    res.recipe.colors = next;
    res.authoredColors = next;
    res.tokens = painted;
    return res;
}

/// Strips JS/JSON5 line comments, block comments, and trailing commas outside string literals.
string stripJson5CommentsAndTrailingCommas(string input) @safe pure {
    char[] noComments;
    noComments.reserve(input.length);
    bool inStr = false;
    bool escaped = false;
    size_t i = 0;
    while (i < input.length) {
        char ch = input[i];
        if (inStr) {
            noComments ~= ch;
            if (escaped) {
                escaped = false;
            } else if (ch == '\\') {
                escaped = true;
            } else if (ch == '"') {
                inStr = false;
            }
            i++;
            continue;
        }
        if (ch == '"') {
            inStr = true;
            noComments ~= ch;
            i++;
            continue;
        }
        if (ch == '/' && i + 1 < input.length && input[i + 1] == '/') {
            i += 2;
            while (i < input.length && input[i] != '\n') i++;
            continue;
        }
        if (ch == '/' && i + 1 < input.length && input[i + 1] == '*') {
            i += 2;
            while (i + 1 < input.length && !(input[i] == '*' && input[i + 1] == '/')) i++;
            i = (i + 1 < input.length) ? i + 2 : input.length;
            continue;
        }
        noComments ~= ch;
        i++;
    }

    char[] clean;
    clean.reserve(noComments.length);
    inStr = false;
    escaped = false;
    for (size_t j = 0; j < noComments.length; j++) {
        char ch = noComments[j];
        if (inStr) {
            clean ~= ch;
            if (escaped) escaped = false;
            else if (ch == '\\') escaped = true;
            else if (ch == '"') inStr = false;
            continue;
        }
        if (ch == '"') {
            inStr = true;
            clean ~= ch;
            continue;
        }
        if (ch == ',') {
            size_t k = j + 1;
            while (k < noComments.length && (noComments[k] == ' ' || noComments[k] == '\t' || noComments[k] == '\r' || noComments[k] == '\n')) {
                k++;
            }
            if (k < noComments.length && (noComments[k] == '}' || noComments[k] == ']')) {
                continue;
            }
        }
        clean ~= ch;
    }
    return cast(string) clean.idup;
}

private bool tokensOf(JSONValue val, out EngineTokens tokens) @safe pure {
    if (val.type != JSONType.object) return false;
    foreach (key; TOKEN_KEYS) {
        auto p = key in val;
        if (p is null || p.type != JSONType.string || p.str.strip.length == 0) {
            return false;
        }
        setToken(tokens, key, p.str.strip);
    }
    return true;
}

private ThemeRecipe recipeOf(JSONValue val) @trusted pure {
    ThemeRecipe r;
    if (val.type != JSONType.object) return r;
    auto patVal = "pattern" in val;
    auto colVal = "colors" in val;
    if (patVal is null || patVal.type != JSONType.string || colVal is null || colVal.type != JSONType.array) {
        return r;
    }
    ThemePattern pat;
    if (!tryParsePattern(patVal.str, pat)) return r;
    size_t need = patternSlots(pat);
    string[] hexes;
    foreach (item; colVal.array) {
        Hsl ignored;
        if (item.type == JSONType.string && tryParseHex(item.str, ignored)) {
            hexes ~= item.str.toLower;
        }
    }
    if (hexes.length < need) return r;
    r.present = true;
    r.pattern = pat;
    r.colors = hexes[0 .. need];
    if (auto lblVal = "labels" in val) {
        if (lblVal.type == JSONType.array) {
            string[] labels;
            foreach (item; lblVal.array) {
                if (item.type == JSONType.string) labels ~= item.str;
            }
            if (labels.length >= need) r.labels = labels[0 .. need];
        }
    }
    return r;
}

ThemeDocument[] parseThemeDocuments(string text) @trusted {
    ThemeDocument[] docs;
    JSONValue root;
    try {
        root = parseJSON(stripJson5CommentsAndTrailingCommas(text));
    } catch (Exception) {
        return docs;
    }
    if (root.type != JSONType.object) return docs;
    auto nameVal = "name" in root;
    if (nameVal is null || nameVal.type != JSONType.string) return docs;
    string name = nameVal.str.strip;
    if (name.length == 0) name = "Untitled";
    string blurb;
    if (auto b = "blurb" in root) {
        if (b.type == JSONType.string) blurb = b.str;
    }

    if (auto te = "themeEngine" in root) {
        if (te.type == JSONType.integer && te.integer == 1) {
            auto schemeVal = "scheme" in root;
            if (schemeVal !is null && schemeVal.type == JSONType.string && (schemeVal.str == "light" || schemeVal.str == "dark")) {
                auto tokVal = "tokens" in root;
                EngineTokens tokens;
                if (tokVal !is null && tokensOf(*tokVal, tokens)) {
                    ThemeDocument doc;
                    doc.themeEngine = 1;
                    doc.name = name;
                    doc.scheme = schemeVal.str == "light" ? EngineScheme.light : EngineScheme.dark;
                    doc.blurb = blurb;
                    if (auto recVal = "recipe" in root) {
                        doc.recipe = recipeOf(*recVal);
                    }
                    if (auto authVal = "authoredColors" in root) {
                        if (authVal.type == JSONType.array) {
                            foreach (item; authVal.array) {
                                if (item.type == JSONType.string) doc.authoredColors ~= item.str.toLower;
                            }
                        }
                    }
                    doc.tokens = tokens;
                    docs ~= doc;
                    return docs;
                }
            }
        }
    }

    if (auto rd = "rundockTheme" in root) {
        if (rd.type == JSONType.integer && rd.integer == 1) {
            if (auto modesVal = "modes" in root) {
                if (modesVal.type == JSONType.object) {
                    foreach (schemeName; ["light", "dark"]) {
                        if (auto tokVal = schemeName in *modesVal) {
                            EngineTokens tokens;
                            if (tokensOf(*tokVal, tokens)) {
                                ThemeDocument doc;
                                doc.themeEngine = 1;
                                doc.name = name;
                                doc.scheme = schemeName == "light" ? EngineScheme.light : EngineScheme.dark;
                                doc.blurb = blurb;
                                doc.tokens = tokens;
                                docs ~= doc;
                            }
                        }
                    }
                    return docs;
                }
            }
        }
    }

    return docs;
}

bool parseThemeDocument(string text, out ThemeDocument doc) @safe {
    auto docs = parseThemeDocuments(text);
    if (docs.length == 0) return false;
    doc = docs[0];
    return true;
}

string serializeTheme(const ref ThemeDocument doc) @safe {
    JSONValue root = JSONValue.emptyObject;
    root["themeEngine"] = JSONValue(1);
    root["name"] = JSONValue(doc.name);
    root["scheme"] = JSONValue(doc.scheme == EngineScheme.light ? "light" : "dark");
    if (doc.blurb.length) root["blurb"] = JSONValue(doc.blurb);
    if (doc.recipe.present) {
        JSONValue rec = JSONValue.emptyObject;
        rec["pattern"] = JSONValue(patternId(doc.recipe.pattern));
        rec["colors"] = JSONValue(doc.recipe.colors);
        if (doc.recipe.labels.length) rec["labels"] = JSONValue(doc.recipe.labels);
        root["recipe"] = rec;
    }
    if (doc.authoredColors.length) root["authoredColors"] = JSONValue(doc.authoredColors);
    JSONValue tok = JSONValue.emptyObject;
    foreach (key; TOKEN_KEYS) {
        tok[key] = JSONValue(getToken(doc.tokens, key));
    }
    root["tokens"] = tok;
    return "// theme-engine theme. One scheme. JSON plus comments and trailing commas.\n"
        ~ root.toPrettyString() ~ "\n";
}
