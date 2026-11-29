#!/usr/bin/env bash
# Re-run every experiment in a single environment and record that environment.
# Usage (from the repository root, after `pip install -r requirements.txt`):
#   bash run_all.sh
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p results/figures
export MPLBACKEND=Agg

echo ">>> Recording the software environment (the first matplotlib import can take a minute)"
python3 - <<'PY' | tee results/environment.txt
import platform, subprocess, sys

def sh(*cmd):
    try:
        return subprocess.run(cmd, capture_output=True, text=True, check=True).stdout.strip()
    except Exception:
        return ""

print("Date      :", sh("date", "-u", "+%Y-%m-%d %H:%M UTC"))
print("Platform  :", platform.platform())
print("Model     :", sh("sysctl", "-n", "hw.model") or "n/a")
print("CPU       :", sh("sysctl", "-n", "machdep.cpu.brand_string") or platform.processor() or platform.machine())
mem = sh("sysctl", "-n", "hw.memsize")
print("Memory    :", f"{int(mem) / 2**30:.0f} GB" if mem.isdigit() else "n/a")
print("Python    :", sys.version.split()[0], f"({sys.executable})")
import importlib
for name in ("numpy", "scipy", "sklearn", "pandas", "matplotlib"):
    print(f"{name:<10}:", importlib.import_module(name).__version__)
PY

for nb in notebooks/0*.ipynb; do
  echo ">>> Running $nb"
  jupyter nbconvert --to notebook --execute --inplace --ExecutePreprocessor.timeout=-1 "$nb"
done

echo "Done: results are in results/, the environment is in results/environment.txt"
