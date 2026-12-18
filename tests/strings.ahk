#Requires AutoHotkey v2.0 64-bit
#SingleInstance Off
#Include ..\data\V2Strings.ahk
CheckString(actual, want, test) {
    if !(actual "" == want "")
        throw Error(test " expected [" want "] but got [" actual "]")
}
TestStringHelpers() {
    ; Init_log starts at the third most recent level, even with intervening lines.
    logText := " Generating level 11`n Generating level 12`nother`n Generating level 13`n Generating level 14"
    position := V1InStr(logText, " Generating level ", 1, 0, 3)
    CheckString(V1SubStr(logText, position, 20), " Generating level 12", "client log history")
    CheckString(V1SubStr("abc", 0), "c", "last character")
    CheckString(V1SubStr("abc", -1), "bc", "last two")
    CheckString(V1SubStr("abc", -99, -1), "ab", "clip negative")
    CheckString(V1SubStr("abc", 2, ""), "", "blank length")
    CheckString(V1InStr("abABaBAb", "AB",, 0, 3), 3, "reverse occurrence")
    CheckString(V1InStr("abABaBAb", "AB", 1, 0), 3, "reverse sensitive")
    CheckString(V1InStr("abABaBAb", "AB",, -1), 5, "reverse skip")
    CheckString(V1InStr("abABaBAb", "AB",,, 2), 3, "forward occurrence")
    CheckString(V1InStr("abc", ""), 1, "empty needle")
    CheckString(V1InStr("abc", "",, 0), 4, "reverse empty needle")
    CheckString(V1InStr("abc", "a",,, 0), 0, "missing occurrence")
    CheckString(V1InStr(Map(), "a"), 0, "nested object")
    CheckString(V1StrReplace("ABabAB", "ab", "x", &n, 2), "xxAB", "counted replacement")
    CheckString(n, 2, "replacement count")
    CheckString(V1StrReplace("ABabAB", "ab",,, 1), "abAB", "replace once")
    CheckString(V1StrReplace("test", ""), "test", "empty replacement")
    CheckString(V1RegExMatch("abc", ".", &out, 0), 3, "regex start")
    CheckString(out, "c", "regex matched text")
    CheckString(V1RegExMatch("abc", "z", &out), 0, "regex miss")
    CheckString(out, "", "reset capture")
    CheckString(V1RegExMatch("abc", "["), "", "partial filter")
    CheckString(V1RegExReplace("abc", ".", "d", &n, 1, -1), "adc", "regex replace")
    CheckString(n, 1, "regex count")
    CheckString(V1Round(100, 2), "100.00", "precision")
    CheckString(V1Round(19.9), 20, "integer price")
    CheckString(V1Round(""), 0, "empty price")
    CheckString(V1Round("", 2), "0.00", "empty decimal price")
    CheckString(V1IsType("ab", "alpha"), true, "letters")
    CheckString(V1IsType("a2", "alnum"), true, "letters and numbers")
    CheckString(V1IsType("1", "number"), true, "digit")
    CheckString(V1InStr("Épée", "épée"), 1, "localized name")
    CheckString(V1StrReplace("Épée", "épée", "sword"), "sword", "localized replacement")
}
try {
    TestStringHelpers()
    FileAppend("String checks passed, AHK " A_AhkVersion "`n", "*")
} catch Error as failure {
    FileAppend(failure.Line " " failure.Message " " failure.Extra "`n", "**")
    ExitApp(1)
}
