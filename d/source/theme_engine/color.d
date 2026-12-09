module theme_engine.color;

import dew.display_list : ColorRgba;
import std.algorithm : clamp, max, min;
import std.conv : to;
import std.format : format;
import std.math : pow, round;
import std.string : indexOf, split, strip, toLower;

struct Hsl {
    double h = 0.0;
    double s = 0.0;
    double l = 0.0;
}

double clampVal(double n, double lo, double hi) @safe @nogc pure nothrow {
    if (n < lo) return lo;
    if (n > hi) return hi;
    return n;
}

double wrapHue(double h) @safe @nogc pure nothrow {
    double m = h % 360.0;
    if (m < 0) m += 360.0;
    return m;
}

private double round1(double n) @safe @nogc pure nothrow {
    return round(n * 10.0) / 10.0;
}

string fmtHsl(Hsl c) @safe pure {
    double h = round1(wrapHue(c.h));
    double s = round1(clampVal(c.s, 0.0, 100.0));
    double l = round1(clampVal(c.l, 0.0, 100.0));
    string fmtNum(double v) {
        long iv = cast(long) round(v);
        if (v == cast(double) iv) {
            return iv.to!string;
        }
        return format("%.1f", v);
    }
    return format("%s %s%% %s%%", fmtNum(h), fmtNum(s), fmtNum(l));
}

bool isHslTriplet(string value) @safe pure {
    Hsl parsed;
    return tryParseHsl(value, parsed);
}

bool tryParseHsl(string value, out Hsl result) @safe pure {
    auto parts = value.strip.split();
    if (parts.length != 3) return false;
    if (parts[1].length < 2 || parts[1][$ - 1] != '%') return false;
    if (parts[2].length < 2 || parts[2][$ - 1] != '%') return false;
    try {
        result.h = parts[0].to!double;
        result.s = parts[1][0 .. $ - 1].to!double;
        result.l = parts[2][0 .. $ - 1].to!double;
        return true;
    } catch (Exception) {
        return false;
    }
}

Hsl parseHsl(string value) @safe pure {
    Hsl res;
    if (tryParseHsl(value, res)) return res;
    return Hsl(0.0, 0.0, 50.0);
}

bool tryParseHex(string input, out Hsl result) @safe pure {
    string h = input.strip;
    if (h.length > 0 && h[0] == '#') h = h[1 .. $];
    if (h.length == 3) {
        h = [h[0], h[0], h[1], h[1], h[2], h[2]];
    } else if (h.length == 8) {
        h = h[0 .. 6];
    }
    if (h.length != 6) return false;
    foreach (ch; h) {
        bool isHex = (ch >= '0' && ch <= '9') || (ch >= 'a' && ch <= 'f') || (ch >= 'A' && ch <= 'F');
        if (!isHex) return false;
    }

    int rByte = h[0 .. 2].to!int(16);
    int gByte = h[2 .. 4].to!int(16);
    int bByte = h[4 .. 6].to!int(16);

    double r = rByte / 255.0;
    double g = gByte / 255.0;
    double b = bByte / 255.0;
    double hi = max(r, max(g, b));
    double lo = min(r, min(g, b));
    double l = (hi + lo) / 2.0;

    if (hi == lo) {
        result = Hsl(0.0, 0.0, l * 100.0);
        return true;
    }

    double d = hi - lo;
    double s = l > 0.5 ? d / (2.0 - hi - lo) : d / (hi + lo);
    double hue;
    if (hi == r) {
        hue = (g - b) / d + (g < b ? 6.0 : 0.0);
    } else if (hi == g) {
        hue = (b - r) / d + 2.0;
    } else {
        hue = (r - g) / d + 4.0;
    }
    result = Hsl((hue / 6.0) * 360.0, s * 100.0, l * 100.0);
    return true;
}

Hsl parseHex(string input) @safe pure {
    Hsl res;
    if (tryParseHex(input, res)) return res;
    return Hsl(0.0, 0.0, 50.0);
}

void hslToRgb(Hsl c, out ubyte r, out ubyte g, out ubyte b) @safe @nogc pure nothrow {
    double h = wrapHue(c.h) / 360.0;
    double s = clampVal(c.s, 0.0, 100.0) / 100.0;
    double l = clampVal(c.l, 0.0, 100.0) / 100.0;
    if (s == 0.0) {
        ubyte v = cast(ubyte) round(l * 255.0);
        r = v;
        g = v;
        b = v;
        return;
    }
    double q = l < 0.5 ? l * (1.0 + s) : l + s - l * s;
    double p = 2.0 * l - q;
    double hue(double t) {
        double x = t;
        if (x < 0.0) x += 1.0;
        if (x > 1.0) x -= 1.0;
        if (x < 1.0 / 6.0) return p + (q - p) * 6.0 * x;
        if (x < 1.0 / 2.0) return q;
        if (x < 2.0 / 3.0) return p + (q - p) * (2.0 / 3.0 - x) * 6.0;
        return p;
    }
    r = cast(ubyte) clampVal(round(hue(h + 1.0 / 3.0) * 255.0), 0.0, 255.0);
    g = cast(ubyte) clampVal(round(hue(h) * 255.0), 0.0, 255.0);
    b = cast(ubyte) clampVal(round(hue(h - 1.0 / 3.0) * 255.0), 0.0, 255.0);
}

ColorRgba hslToColorRgba(Hsl c, ubyte a = 255) @safe @nogc pure nothrow {
    ubyte r, g, b;
    hslToRgb(c, r, g, b);
    return ColorRgba.rgba(r, g, b, a);
}

ColorRgba tripletToColorRgba(string triplet, ubyte a = 255) @safe pure {
    return hslToColorRgba(parseHsl(triplet), a);
}

string hslToHex(Hsl c) @safe pure {
    ubyte r, g, b;
    hslToRgb(c, r, g, b);
    return format("#%02x%02x%02x", r, g, b);
}

private double channelLum(ubyte v) @safe @nogc pure nothrow {
    double s = v / 255.0;
    return s <= 0.04045 ? s / 12.92 : pow((s + 0.055) / 1.055, 2.4);
}

double luminance(Hsl c) @safe @nogc pure nothrow {
    ubyte r, g, b;
    hslToRgb(c, r, g, b);
    return 0.2126 * channelLum(r) + 0.7152 * channelLum(g) + 0.0722 * channelLum(b);
}

double contrastRatio(Hsl a, Hsl b) @safe @nogc pure nothrow {
    double l1 = luminance(a);
    double l2 = luminance(b);
    double hi = max(l1, l2);
    double lo = min(l1, l2);
    return (hi + 0.05) / (lo + 0.05);
}

Hsl firstPassing(Hsl start, const(Hsl)[] backgrounds, double minRatio, bool towardDarker) @safe @nogc pure nothrow {
    double step = towardDarker ? -0.4 : 0.4;
    Hsl current = Hsl(wrapHue(start.h), clampVal(start.s, 0.0, 100.0), clampVal(start.l, 0.0, 100.0));
    foreach (_; 0 .. 260) {
        bool allPass = true;
        foreach (bg; backgrounds) {
            if (contrastRatio(current, bg) < minRatio) {
                allPass = false;
                break;
            }
        }
        if (allPass) return current;
        double next = current.l + step;
        if (next < 0.0 || next > 100.0) return current;
        current.l = next;
    }
    return current;
}

Hsl inkFor(Hsl bg) @safe @nogc pure nothrow {
    Hsl white = Hsl(bg.h, min(bg.s, 12.0), 98.0);
    Hsl black = Hsl(bg.h, min(bg.s, 16.0), 8.0);
    bool pickWhite = contrastRatio(white, bg) >= contrastRatio(black, bg);
    Hsl pick = pickWhite ? white : black;
    if (contrastRatio(pick, bg) >= 4.5) return pick;
    Hsl[1] bgArr = [bg];
    return firstPassing(pick, bgArr[], 4.5, !pickWhite);
}

unittest {
    Hsl c;
    assert(tryParseHex("#16120f", c));
    assert(hslToHex(c) == "#16120f");
    assert(tryParseHsl("25 12% 8%", c));
    assert(fmtHsl(c) == "25 12% 8%");
    assert(contrastRatio(Hsl(0, 0, 100), Hsl(0, 0, 0)) > 20.9);
}
