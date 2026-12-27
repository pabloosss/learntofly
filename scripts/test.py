"""Testy Godota. Uruchom z dowolnego katalogu: python3 scripts/test.py."""
import argparse
import os
from pathlib import Path
import subprocess
import sys
import tempfile

GAME = Path(__file__).resolve().parents[1] / "game"
RATES = (30, 60, 120, 144, 240)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", default=os.environ.get("GODOT", "godot"))
    parser.add_argument("--profile", action="store_true", help="Pomiar kosztu rysowania na CPU")
    parser.add_argument("--loopback", action="store_true", help="Próba dwóch graczy przez 127.0.0.1")
    parser.add_argument("--timeout", type=int, default=60, help="Limit sekund na jedną próbę")
    parser.add_argument("--skip-import", action="store_true")
    args = parser.parse_args()
    failures = []
    traces = {"farma": {}, "przystań": {}}

    with tempfile.TemporaryDirectory(prefix="kurczak-qa-") as folder:
        env = dict(os.environ, XDG_DATA_HOME=folder, APPDATA=folder)
        common = [args.godot, "--headless", "--path", str(GAME)]

        def run(name, *flags):
            limit = max(args.timeout, 180) if name == "import" else args.timeout
            try:
                result = subprocess.run(common + list(flags), capture_output=True,
                                        text=True, encoding="utf-8", errors="replace",
                                        env=env, timeout=limit)
            except subprocess.TimeoutExpired as exc:
                # Godot może dalej czekać na klatki po błędzie w skrypcie SceneTree.
                log = (exc.stdout or b"") + (exc.stderr or b"")
                print(f"FAIL {name} (limit {limit} s)", flush=True)
                print(log[-4000:].decode("utf-8", "replace"), flush=True)
                failures.append(name)
                return ""
            log = result.stdout + result.stderr
            if result.returncode or "ERROR:" in log:
                print(f"FAIL {name}\n{log[-4000:]}", flush=True)
                failures.append(name)
            else:
                print(f"OK   {name}", flush=True)
            return log

        if not args.skip_import:
            run("import", "--import")
            if failures:
                return 1
        for path in sorted((GAME / "tests").glob("*.gd")):
            name = path.stem
            if name == "profile" and not args.profile:
                continue
            flags = ["--script", f"res://tests/{path.name}"]
            if name == "lan" and args.loopback:
                flags += ["--", "--loopback"]
            if name == "replay":
                for stage, extra in (("farma", []), ("przystań", ["--", "--polar"])):
                    for rate in RATES:
                        log = run(f"{name} {stage} @ {rate}", "--fixed-fps", str(rate), *flags, *extra)
                        lines = [line for line in log.splitlines() if line.startswith("REPLAY ")]
                        if len(lines) == 1:
                            traces[stage][rate] = lines[0]
                continue
            log = run(f"{name} @ 144", "--fixed-fps", "144", *flags)
            if name == "profile":
                print("    mediana / p95")
                for line in log.splitlines():
                    if line.startswith("CPU "):
                        print("   ", line)
    for stage, results in traces.items():
        if len(results) != len(RATES) or len(set(results.values())) != 1:
            print("Brak identycznych przebiegów przy wszystkich FPS", stage, results)
            failures.append("replay " + stage)
        else:
            print("Zgodne przebiegi", stage, RATES, "FPS", results[144])
    if failures:
        print("Nieudane próby", failures)
    return int(bool(failures))


if __name__ == "__main__":
    sys.exit(main())
