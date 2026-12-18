"""Run the Exile UI secondary script with a synthetic client and native Windows IPC.

Windows only. Run python tests/worker.py <path to AutoHotkey64.exe>.
Each run gets isolated settings, a unique title and two owned subprocesses.
"""
import argparse
from pathlib import Path
import re
import secrets
import shutil
import subprocess
import tempfile
import time

REPORT = r'''
#NoTrayIcon
#Warn All, Off
OnError(ReportFailure)
ReportFailure(err, *) {
    FileAppend(err.Message " " err.Extra Chr(10) err.Stack Chr(10), "**", "UTF-8")
    ExitApp(2)
}
'''
FIXTURE = r'''
#Requires AutoHotkey v2.0.34 64-bit
#SingleInstance Off
#Include data\V2Objects.ahk
#Include data\JSON.ahk
#Include data\V2Commands.ahk

TestWorker()
ExitApp(0)

TestWorker() {
    fake := Gui("-Caption +ToolWindow +E0x20 -DPIScale", "@GAME@")
    WinSetTransparent(0, fake.Hwnd)
    fake.Show("NA x0 y0 w1280 h720")
    FileAppend("ready", "ready.txt")
    target := WinWait("@WORKER@", , 8)
    if !target
        throw Error("Worker window was not created.")
    packet := V1Map("PID", DllCall("GetCurrentProcessId"),
        "monitor", V1Map("x", 0, "y", 0, "w", 1280, "h", 720),
        "client", V1Map("x", 0, "y", 0, "x0", 0, "y0", 0, "xc", 640, "yc", 360,
                           "h0", 720, "w0", 1280, "h", 720, "w", 1280))
    for msg in [JSON.Dump(packet), "wait=1", "areaID=login", "iteminfo=1", "iteminfo-compare=1",
                'pixel-inventory={"color1":"0x112233"}', "wait=0"] {
        if !StringSend(msg, target)
            throw Error("No WM_COPYDATA reply for " msg)
    }
    FileAppend("WM_COPYDATA replies received" Chr(10), "*")
    snapshot := ReadTick(target)
    if !snapshot.pixels.HasKey("gamescreen") || !snapshot.pixels.HasKey("inventory")
        throw Error("Missing pixel-check output.")
    if snapshot.pixels.HasKey("close_button") != @POE2@
        throw Error("Unexpected game version.")
    ; Use the real worker's refresh and speed controls.
    SendMessage(0x8001, 0, 0, , target)
    SendMessage(0x8001, 1, 4, , target)
    ReadTick(target, Max(15, snapshot["clone-speed"]))
    ; Keep the worker alive long enough for it to verify our parent PID.
    Sleep(1100)
    PostMessage(0x8000, 0, 0, , target)
    if !WinWaitClose(target, , 2)
        throw Error("Worker did not shut down.")
}

ReadTick(target, minimum := 0) {
    loop 60 {
        Sleep(50)
        reading := Trim(WinGetText(target), Chr(13) Chr(10))
        if !reading
            continue
        tick := JSON.Load(reading)
        if tick["clone-speed"] > minimum {
            FileAppend("Worker output " reading Chr(10), "*")
            return tick
        }
    }
    throw Error("No timer output above " minimum " Hz.")
}
Blank(value) => value = ""
'''


def run(app, exe, version):
    with tempfile.TemporaryDirectory(prefix="eui-worker-") as temp:
        base = Path(temp)
        suffix = "".join(secrets.choice("ABCDEFGHJKLMNPQRSTUVWXYZ") for _ in range(16))
        title = "WorkerGame" + suffix + (" 2" if version == 2 else "")
        worker = "WorkerComms" + suffix
        for folder in ("modules", "data", "ini", "ini 2", "client"):
            (base / folder).mkdir()
        # Keep the timer callbacks and IPC handlers intact, redirecting
        # only window lookups away from the game and any real overlay.
        for folder in ("modules", "data"):
            for f in (app / folder).glob("*.ahk"):
                text = f.read_text(encoding="utf-8-sig")
                text = re.sub(r"(?i)ahk_class POEWindowClass", title, text)
                text = re.sub(r"(?i)ahk_exe GeForceNOW\.exe", "ahk_exe " + suffix + ".exe", text)
                text = text.replace("LLK-UI: B-Thread", worker)
                text = text.replace("LLK-UI: ", suffix + ": ")
                if f.name == "_secondary thread.ahk":
                    text = text.replace("#SingleInstance Force", "#SingleInstance Off")
                if f.name == "_functions.ahk":
                    # Use the actual sender and receiver on opposite sides.
                    send = re.search(r"(?ms)^StringSend\(.*?^\}", text).group()
                (base / folder / f.name).write_text(text, encoding="utf-8")
        shutil.copyfile(app / "data/Resolutions.ini", base / "data/Resolutions.ini")
        fixture = FIXTURE.replace("@GAME@", title).replace("@WORKER@", worker)
        fixture = fixture.replace("@POE2@", str(int(version == 2)))
        (base / "fixture.ahk").write_text(fixture + send + "\n", encoding="utf-8")
        (base / "report.ahk").write_text(REPORT, encoding="utf-8")
        # CheckClient inspects the EXE's enclosing directory for a "2".
        client = base / "client/fixture.exe"
        shutil.copyfile(exe, client)
        children = []

        def launch(interpreter, script):
            process = subprocess.Popen(
                [interpreter, "/ErrorStdOut=UTF-8", "/include", base / "report.ahk", base / script],
                cwd=base, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                encoding="utf-8", errors="replace",
            )
            children.append(process)
            return process

        try:
            monitor = launch(client, "fixture.ahk")
            for _ in range(300):
                if (base / "ready.txt").exists():
                    break
                if monitor.poll() is not None:
                    raise RuntimeError("Fixture failed to start")
                time.sleep(0.01)
            else:
                raise TimeoutError("Timed out starting fixture")
            secondary = launch(exe, "modules/_secondary thread.ahk")
            monitor.wait(timeout=20)
            if monitor.returncode:
                raise RuntimeError(f"Fixture failed, exit {monitor.returncode}")
            if secondary.wait(timeout=2):
                raise RuntimeError("Worker failed")
            ini = "ini 2" if version == 2 else "ini"
            if not (base / ini / "clone frames.ini").exists():
                raise RuntimeError("Worker did not create settings in the app directory")
        finally:
            for child in children:
                if child.poll() is None:
                    child.kill()
                print(child.communicate(timeout=5)[0], end="")
        print(f"PASS: PoE {version} secondary worker")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("interpreter", type=Path)
    args = parser.parse_args()
    for version in (1, 2):
        run(Path(__file__).resolve().parent.parent, args.interpreter.resolve(), version)
