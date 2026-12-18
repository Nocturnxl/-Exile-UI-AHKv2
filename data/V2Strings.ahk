; Preserve Exile UI's existing offset conventions and StringCaseSense, Locale
; while using the v2 string primitives. The log parser also searches backwards
; for the third most recent level, so start and occurrence must change together.
V1SubStr(text, start, length?) {
    start := V1StringOffset(start)
    if IsObject(text)
        return ""
    if IsSet(length)
        return SubStr(text, start, IsNumber(length) ? Integer(length) : 0)
    return SubStr(text, start)
}

V1StringOffset(start) {
    start := IsNumber(start) ? Integer(start) : 0
    return start > 0 ? start : start - 1
}

V1InStr(text, needle, sensitive := false, start := 1, occurrence := 1) {
    ; LLK_HasVal may encounter nested objects before it recurses.
    if IsObject(text)
        text := ""
    start := V1StringOffset(start)
    occurrence := IsNumber(occurrence) ? Integer(occurrence) : 0
    if occurrence < 1
        return 0
    if IsObject(needle) || needle = "" {
        pos := start < 0 ? StrLen(text) + start + 2 : start
        return pos > 0 && pos <= StrLen(text) + 1 ? pos : 0
    }
    return InStr(text, needle, sensitive ? true : "Locale", start, start < 0 ? -occurrence : occurrence)
}

V1StrReplace(text, needle, replacement := "", &count?, limit := -1) {
    if IsObject(text)
        text := ""
    if IsObject(needle) || needle = "" {
        count := 0
        return text
    }
    return StrReplace(text, needle, IsObject(replacement) ? "" : replacement, "Locale", &count, IsNumber(limit) ? Integer(limit) : 0)
}

V1RegExMatch(text, pattern, &result?, start := 1) {
    ; User-entered filters can be incomplete while a search box is edited.
    try {
        pos := RegExMatch(IsObject(text) ? "" : text, pattern, &match, V1StringOffset(start))
        result := pos ? match[0] : ""
        return pos
    } catch Error {
        result := ""
        return ""
    }
}

V1RegExReplace(text, pattern, replacement := "", &count?, limit := -1, start := 1) {
    if IsObject(text)
        text := ""
    try return RegExReplace(text, pattern, replacement, &count, IsNumber(limit) ? Integer(limit) : 0, V1StringOffset(start))
    catch Error {
        count := 0
        return text
    }
}

V1Round(value, digits := 0) {
    ; v1 counted a blank numeric field as zero. v2 Round preserves trailing
    ; zeroes for positive precision once the inputs are numeric.
    return Round(IsNumber(value) ? value : 0, IsNumber(digits) ? Integer(digits) : 0)
}

V1IsType(value, kind) {
    switch kind {
        case "number": return IsNumber(value)
        case "alpha": return IsAlpha(value, "Locale")
        case "alnum": return IsAlnum(value, "Locale")
        default: return false
    }
}
