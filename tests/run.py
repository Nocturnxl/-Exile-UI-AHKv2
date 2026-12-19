"""Run Exile UI v2 tests on Windows. No live game or key input required."""
from pathlib import Path
import argparse
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parent.parent
TESTS = ROOT / "tests"


def check_literal_calls():
    # AHK v2 parses a quote immediately followed by "(" as a callable string.
    # Skip line comments, escaped quotes and parentheses inside the literal.
    token = re.compile(r"""(?:^|\s);.*|"(?:`.|[^"`])*"|'(?:`.|[^'`])*'""")
    for path in (ROOT / "modules").glob("*.ahk"):
        if path.name.startswith("hotkeys custom"):
            continue
        for number, line in enumerate(path.read_text(encoding="utf-8-sig").splitlines(), 1):
            for match in token.finditer(line):
                if line.startswith("(", match.end()):
                    raise ValueError(f"{path.name}:{number} calls a literal as a function")


def run(*command):
    result = subprocess.run(command, cwd=ROOT, timeout=120, capture_output=True)
    for stream in (result.stdout, result.stderr):
        if stream:
            print(stream.decode("utf-8", errors="replace").strip(), flush=True)
    result.check_returncode()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("interpreter", type=Path, help="64-bit AutoHotkey v2.0.34 or later in the v2 series")
    parser.add_argument("--ocr", action="store_true", help="Also exercise Windows OCR with an English language pack")
    args = parser.parse_args()
    exe = args.interpreter.resolve()
    if not exe.is_file():
        parser.error("AutoHotkey executable not found")
    check_literal_calls()
    for path in ("Exile UI.ahk", "modules/_ocr thread.ahk", "modules/_secondary thread.ahk"):
        run(exe, "/ErrorStdOut=UTF-8", "/validate", ROOT / path)
        print(f"Validated {path}", flush=True)
    for script in sorted(TESTS.glob("*.ahk")):
        options = []
        if script.stem == "external" and args.ocr:
            options.append("--ocr")
        if script.stem == "objects":
            options.append("--all")
        run(exe, "/ErrorStdOut=UTF-8", script, *options)
    run(sys.executable, TESTS / "startup.py", exe, "--all-tabs")
    run(sys.executable, TESTS / "startup.py", exe, "--no-log", "--delayed-client")
    run(sys.executable, TESTS / "worker.py", exe)


if __name__ == "__main__":
    main()
