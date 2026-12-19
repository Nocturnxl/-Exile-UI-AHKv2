"""Run offline startup, log, timer and settings checks with a synthetic client.

    py tests/startup.py "C:\\Program Files\\AutoHotkey\\v2\\AutoHotkey64.exe"

Use a clean checkout. All INI files and the mock client log live in a temporary
directory. A transparent, non-activating window stands in for Path of Exile.
Input, timer scheduling and external requests are disabled in the snapshot.
"""
from pathlib import Path
from tempfile import TemporaryDirectory
import argparse
import re
import secrets
import shutil
import subprocess
import sys


HERE = Path(__file__).resolve().parent
APP = HERE.parent
MAIN = "Exile UI.ahk"
PRELUDE = r'''
#SingleInstance Off
#NoTrayIcon
#Warn All, Off
OnError(FixtureFailure)
FixtureFailure(e, *) {
    FileAppend(e.Message " (" e.Extra ") " e.File "(" e.Line ")" Chr(10) e.Stack Chr(10), "**", "UTF-8")
    try OnExit(EUI_Exit, 0)
    ExitApp(2)
}
FixtureSkip(*) => 0
FixtureHotkey(key, callback, *) {
    if key = "" || !HasMethod(callback, "Call")
        throw Error("Invalid hotkey or callback", -1, key)
}
FixtureMouse(&x?, &y?, &win?, &ctrl?, *) {
    x := 600, y := 300
    win := FixtureHoverWindow ? FixtureHoverWindow : FixtureWindow.Hwnd
    ctrl := FixtureHoverControl
}
FixtureKeyWait(key, options := "") {
    ; Simulate holding Escape and releasing mouse buttons immediately.
    return !(key = "ESC" && options = "T0.25")
}
FixtureActivate(target, *) {
    global FixtureFocused
    if target = "ahk_group poe_window"
        FixtureFocused := true
}
FixtureActive(target, *) {
    if !FixtureFocused
        return 0
    return (target = "ahk_group poe_window" || target = "ahk_group poe_ahk_window"
        || target = "ahk_id " FixtureWindow.Hwnd) ? FixtureWindow.Hwnd : 0
}
FixtureClick(name) {
    global vars
    ctrl := GuiCtrlFromHwnd(vars.hwnd.settings[name])
    vars.general.cMouse := ctrl.Hwnd, vars.general.wMouse := vars.hwnd.settings.main
    ctrl.Handler.Call(ctrl, 0)
}
FixtureVisible(hwnd) => hwnd && DllCall("IsWindowVisible", "ptr", hwnd, "int")
FixtureBlock(*) {
    throw Error("Unexpected request for a dialog or external process during offline startup")
}
FixtureShowError(message, *) {
    throw Error(message)
}
SetWorkingDir(A_ScriptDir)
DllCall("SetThreadDpiAwarenessContext", "ptr", -3, "ptr")
FixtureWindow := Gui("-Caption +ToolWindow -DPIScale +E0x20", "@TITLE@")
WinSetTransparent(0, FixtureWindow.Hwnd)
if !@DELAYED@
    FixtureWindow.Show("NA x0 y0 w1280 h720")
FixtureClipboard := ""
FixtureHoverWindow := FixtureHoverControl := 0
FixtureFocused := true
#HotIf false
'''
WAIT_CHECKS = r'''
    ; Evaluate the real Sanctum left-click criterion without sending mouse input.
    if @SANCTUM_CLICK@
        throw Error("Sanctum hotkey active without a game client")
    if !A_IsSuspended
        throw Error("Hotkeys enabled while waiting for a client")
    FixtureWindow.Show("NA x0 y0 w1280 h720")
    FileAppend("PASS: client wait and Sanctum click check" Chr(10), "*")
'''
CHECKS = r'''
if A_IsSuspended || !!win_not_exist != @DELAYED@
    throw Error("Unexpected client wait or hotkey state after startup")
FileAppend("STARTUP finished. Client " vars.client.w "x" vars.client.h ", area '" vars.log.areaID "', level '" vars.log.arealevel "', sections " vars.settings.sections.Count() Chr(10), "*")
if vars.hwnd.poe_client != FixtureWindow.Hwnd || vars.client.w != 1280 || vars.client.h != 720
    throw Error("Unexpected client")
if !!vars.poe_version != @GAME2@
    throw Error("Unexpected PoE version")
if !vars.settings.sections.Count() || vars.general.MultiThreading
    throw Error("Unexpected startup settings")
if @CHECK_LOG@ && (vars.log.areaID != "@AREA@" || vars.log.arealevel != 3)
    throw Error("Fixture log was not parsed correctly")
EUI_Tick()
; The fast timer does most of its work on even ticks.
Loop 10
    Loop_main()
if @CHECK_LOG@ {
    nextEntry := '2026/12/17 00:00:04 0 abc [DEBUG Client 1] Generating level 4 area "@NEXT@" with seed 4.'
    writer := FileOpen(vars.log.file_location, "a", "UTF-8-RAW")
    writer.Write(nextEntry Chr(13) Chr(10))
    writer.Close()
}
Log_Loop()
if @CHECK_LOG@ && (vars.log.areaID != "@NEXT@" || vars.log.arealevel != 4)
    throw Error("Log tick failed to apply area change", -1, vars.log.areaID)
; Enter Settings through both real callbacks instead of calling only page builders.
if A_TrayMenu.Default != "Settings"
    throw Error("Tray double-click is not bound to Settings")
FixtureFocused := false
EUI_TraySettings("Settings", 1, A_TrayMenu)
Loop 6
    Loop_main()
if !FixtureFocused || !FixtureVisible(vars.hwnd.settings.main)
    throw Error("Tray settings disappeared after focus loss")
FixtureClick("winx")
Hotkeys_ESC()
if !FixtureVisible(vars.hwnd.radial.settings)
    throw Error("Long Escape did not open the gear menu")
Gui_RadialMenu2(vars.hwnd.radial.settings)
if !FixtureVisible(vars.hwnd.settings.main) || vars.settings.active != "general"
    throw Error("Gear did not open Settings")
fixtureHoverCount := 0
fixtureTabs := @ALL_TABS@ ? vars.settings.sections : V1Array("general")
for fixtureIndex, fixtureTab in fixtureTabs {
    Settings_menu(fixtureTab, 1)
    if vars.settings.active != fixtureTab || vars.settings.wait || !WinExist(vars.hwnd.settings.main)
        throw Error("Settings page failed to open", -1, fixtureTab)
    if WinGetTransparent(vars.hwnd.settings.main) != 0
        throw Error("Expected a transparent settings window", -1, fixtureTab)
    if WinGetControlsHwnd(vars.hwnd.settings.main).Length < 10
        throw Error("Expected populated settings controls", -1, fixtureTab)
    FixtureHoverWindow := vars.hwnd.settings.main
    FixtureHoverControl := vars.hwnd.settings.background_general
    Loop 2
        Loop_main()
    if !FixtureVisible(vars.hwnd.help_tooltips.main) || vars.general.active_tooltip != FixtureHoverControl
        throw Error("Settings hover did not show a tooltip", -1, fixtureTab)
    fixtureHoverCount += 1
    FixtureHoverWindow := FixtureHoverControl := 0
    Loop 10
        Loop_main()
}
FileAppend("PASS: tray, Escape, gear and " fixtureHoverCount " page hover checks" Chr(10), "*")
if @ALL_TABS@ {
    FixtureClick("leveling tracker")
    FixtureClick("enable")
    if !settings.features.leveltracker
        throw Error("Act Tracker did not enable")
    FixtureClick("profile1")
    if !FileExist("ini" vars.poe_version "\leveling guide.ini")
        throw Error("First Act Tracker guide was not created")
    FixtureClick("profile2")
    FixtureClick("profile2")
    if settings.leveltracker.profile != 2 || !FileExist("ini" vars.poe_version "\leveling guide2.ini")
        throw Error("Failed to switch to a second guide")
    FixtureClick("winx")
    if !FixtureVisible(vars.hwnd.leveltracker.main) {
        Hotkeys_ESC()
        Gui_RadialMenu2(vars.hwnd.radial.leveltracker)
    }
    if !FixtureVisible(vars.hwnd.leveltracker.main) || !vars.leveltracker.guide.import.Count()
        throw Error("Missing Act Tracker overlay or pages")
    FileAppend("PASS: Act Tracker, two guide slots, " vars.leveltracker.guide.import.Count() " pages" Chr(10), "*")
}
FileAppend("PASS: PoE @GAME@ offline startup, timer callbacks, " fixtureTabs.Count() " settings page(s)" Chr(10), "*")
ExitApp(0)
'''


def prepare(base, exe, version, no_log, all_tabs, delayed_client=False):
    game2 = int(version == 2)
    suffix = "".join(secrets.choice("ABCDEFGHJKLMNPQRSTUVWXYZ") for _ in range(12))
    title = "ExileOfflineSmoke" + suffix + (" 2" if game2 else "")
    area = "g1_3" if game2 else "1_1_3"
    source = base / "app"
    client = base / "client"
    (client / "logs").mkdir(parents=True)
    shutil.copy2(exe, client / "ahk.exe")
    if not no_log:
        history = "".join(
            f'2026/12/17 00:00:0{i} 0 abc [DEBUG Client 1] Generating level {i} area "{zone}" with seed {i}.\n'
            for i, zone in enumerate(("1_1_1", "1_1_2", area), 1))
        (client / "logs" / "Client.txt").write_text(history)
    (client / "production_Config.ini").write_text(
        "[Display]\nfullscreen=false\nborderless_windowed_fullscreen=true\n[Language]\nlanguage=en\n")
    source.mkdir()
    for tree in ("data", "img", "modules", "cheat-sheets 2"):
        shutil.copytree(APP / tree, source / tree, ignore=shutil.ignore_patterns("hotkeys custom*"))
    shutil.copy2(APP / MAIN, source / MAIN)
    (source / "data" / "log.txt").write_text("")
    for folder in ("ini", "ini 2"):
        (source / folder).mkdir()
        (source / folder / "config.ini").write_text(
            f"[Settings]\nPoE config-file={client / 'production_Config.ini'}\n"
            "disable multi-threading=1\nupdate auto-check=0\nupdate notification=0\n"
            "kill script=1\nkill-timeout=1\nenable browser features=0\nanimations=0\n"
            "[versions]\nini=16402\n", encoding="utf-16")
    prelude = PRELUDE.replace("@TITLE@", title).replace("@DELAYED@", str(int(delayed_client)))
    if delayed_client:
        bindings = (source / "modules/hotkeys.ahk").read_text(encoding="utf-8-sig")
        criterion = re.search(r"(?im)^#HotIf (.+)\n\*LButton::Sanctum_Mark\(", bindings)
        if not criterion:
            raise RuntimeError("Could not locate the Sanctum left-click criterion")
        wait_checks = WAIT_CHECKS.replace("@SANCTUM_CLICK@", criterion[1])
    checks = CHECKS.replace("@GAME2@", str(game2)).replace("@GAME@", str(version))
    checks = checks.replace("@DELAYED@", str(int(delayed_client)))
    checks = checks.replace("@CHECK_LOG@", str(int(not no_log))).replace("@AREA@", area)
    checks = checks.replace("@NEXT@", "g1_4" if game2 else "1_1_4")
    checks = checks.replace("@ALL_TABS@", str(int(all_tabs)))
    for file in source.rglob("*.ahk"):
        text = file.read_text(encoding="utf-8-sig")
        # Redirect every lookup to our own unique title, including window groups.
        text = re.sub(r"(?i)ahk_class POEWindowClass", title, text)
        text = re.sub(r"(?i)ahk_exe GeForceNOW.exe", "ahk_exe OfflineFixtureNone.exe", text)
        text = re.sub(r"(?i)\bA_(MyDocuments|Desktop)\b", "A_ScriptDir", text)
        text = re.sub(r"(?i)\bA_Clipboard\b", "FixtureClipboard", text)
        # Disable static and dynamic key handling, outgoing calls, dialogs and timers.
        if file.name == "hotkeys.ahk":
            # Keep #HotIf criteria so AHK can validate the dynamic HotIf calls
            # against them, but omit every static key binding.
            helpers, _, bindings = text.partition("\n#HotIf")
            criteria = re.findall(r"(?im)^#HotIf\b.*$", "#HotIf" + bindings)
            text = helpers + "\n" + "\n".join(criteria)
        if re.search(r"(?im)^\s*[^\s;]+(?: up)?::", text):
            raise RuntimeError(f"Unisolated hotkey in {file.name}")
        text = re.sub(r"(?i)\bHotkey\(", "FixtureHotkey(", text)
        text = re.sub(r"(?i)(?<![\w.])(Send|SendInput|SendEvent|Click|MouseMove|TraySetIcon|SoundBeep|"
                      r"SetTimer|WinActivate|OnMessage|GetKeyState)\(",
                      "FixtureSkip(", text)
        text = re.sub(r"(?i)\bKeyWait\(", "FixtureKeyWait(", text)
        text = re.sub(r"(?i)\bWinWaitActive\(", "FixtureActive(", text)
        text = re.sub(r"(?i)(?<![\w.])(Run|RunWait|Reload|MsgBox|FileSelect|Download)\(", "FixtureBlock(", text)
        text = re.sub(r"(?i)(EUI_Status\()(Run|Download)(?=,)", r"\1FixtureBlock", text)
        text = re.sub(r"(?i)(EUI_Status\()WinActivate(?=,)", r"\1FixtureActivate", text)
        text = re.sub(r"(?i)(EUI_Status\()(WinSetTransparent|WinSetTransColor|ControlFocus)(?=,)",
                      r"\1FixtureSkip", text)
        text = re.sub(r"(?i)\bMouseGetPos\(", "FixtureMouse(", text)
        text = re.sub(r"(?i)\bWinActive\(", "FixtureActive(", text)
        text = text.replace('ComObject("WinHttp.WinHttpRequest.5.1")', 'FixtureBlock()')
        if file.name == "_functions.ahk":
            text = re.sub(r"(?im)^(HTTPtoVar\([^\n]*\n\{)", r'\1\n    return ""', text)
            text = re.sub(r"(?im)^(LLK_Error\((\w+)[^\n]*\n\{)", r"\1\n    FixtureShowError(\2)", text)
        elif file.name == "V2Gui.ahk":
            if 'win.Show(opts)' not in text:
                raise RuntimeError("Unable to isolate GUI visibility")
            text = text.replace('win.Show(opts)', 'WinSetTransparent(0, win.Hwnd), win.Show("NA " opts)')
        elif file.name == MAIN:
            text = re.sub(r"(?im)^#(?:SingleInstance|UseHook|Hotstring)\b.*$", "", text)
            if delayed_client:
                text, count = re.subn(r'(?im)^\s*win_not_exist := 1$', lambda m: m[0] + wait_checks, text)
                if count != 1:
                    raise RuntimeError("Could not locate the client wait loop")
            text, count = re.subn(r'(?im)^LLK_Log\("waiting for focus on client-window.*$', lambda m: m[0] + checks, text)
            if count != 1 or title not in text or "#Requires AutoHotkey v2" not in text:
                raise RuntimeError("Unable to isolate the startup sequence")
            text = prelude + text
        file.write_text(text, encoding="utf-8")
    return [client / "ahk.exe", "/ErrorStdOut=UTF-8", source / MAIN], source


def run(options, game):
    with TemporaryDirectory(prefix="exile-ui-offline-") as path:
        base = Path(path).resolve()
        command, cwd = prepare(base, options.interpreter.resolve(), game, options.no_log, options.all_tabs,
                               options.delayed_client)
        try:
            p = subprocess.run(command, cwd=cwd, capture_output=True, timeout=options.timeout,
                               creationflags=subprocess.CREATE_NO_WINDOW)
            stdout = p.stdout.decode("utf-8", "replace")
            stderr = p.stderr.decode("utf-8", "replace")
            print(stdout, stderr.replace(str(cwd), "."), sep="", end="")
            result = p.returncode or int("PASS: PoE" not in stdout)
        except subprocess.TimeoutExpired:
            print("Startup timed out", file=sys.stderr)
            result = 124
        if options.verbose or result:
            print((cwd / "data/log.txt").read_text(encoding="utf-8-sig", errors="replace").strip())
        return result


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    parser = argparse.ArgumentParser()
    parser.add_argument("interpreter", type=Path, help="Path to 64-bit AutoHotkey v2.0.34 or newer")
    parser.add_argument("--game", type=int, choices=(1, 2), help="Restrict tests to one game")
    parser.add_argument("--timeout", type=int, default=30, help="Maximum seconds to run each fixture")
    parser.add_argument("--no-log", action="store_true", help="Simulate a client without a log file")
    parser.add_argument("--delayed-client", action="store_true", help="Start the overlay before the client")
    parser.add_argument("--all-tabs", action="store_true", help="Render every page of settings")
    parser.add_argument("--verbose", action="store_true")
    args = parser.parse_args()
    if not args.interpreter.is_file():
        parser.error("Interpreter file not found")
    versions = [args.game] if args.game else [1, 2]
    sys.exit(max(run(args, version) for version in versions))
