#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
course_tmp=$(mktemp -d)
trap 'rm -rf -- "$course_tmp"' EXIT

git clone --depth 1 https://github.com/pvateekul/2110446_DSDE_2026s2.git "$course_tmp"

python3 - "$course_tmp" <<'PY'
from pathlib import Path
import re
import sys

source = Path(sys.argv[1])

# Skip upstream notebooks whose renamed copies already exist locally.
for folder, pattern, replacement in (
    ("code/Week02_DataPrep", r"^Lab01_", "Lab02_"),
    ("code/Week03_ML", r"^(\d+)_", lambda match: f"Lec03_{int(match[1]):02d}_"),
):
    for notebook in (source / folder).glob("*.ipynb"):
        local_name = re.sub(pattern, replacement, notebook.name)
        local_path = Path(folder) / local_name
        if local_name != notebook.name and (local_path.exists() or local_path.is_symlink()):
            notebook.unlink()
PY

rsync -rv --ignore-existing --exclude='.git' "$course_tmp/" ./

# run ./update-dsde-repo.sh
