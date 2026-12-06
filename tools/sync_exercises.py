#!/usr/bin/env python3
"""Generate the learner-facing `exercises/` project from `solutions/`.

Every region of a solution file that looks like

    // SOLUTION 3.2: a short hint
    ...reference code...
    // END

becomes

    todo as "3.2: a short hint"

A block that starts at column 0 (a helper function in the reference solution)
is removed from the stub entirely.

Tests, the runner, and gleam.toml are copied unchanged.

Usage:
    tools/sync_exercises.py                 create any missing exercise files
    tools/sync_exercises.py --force         regenerate everything (overwrites!)
    tools/sync_exercises.py --chapter 3     regenerate one chapter (overwrites)
    tools/sync_exercises.py --check         exit 1 if exercises/ is missing files
"""

from __future__ import annotations

import argparse
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SOLUTIONS = ROOT / "solutions"
EXERCISES = ROOT / "exercises"

BLOCK = re.compile(
    r"^(?P<indent>[ \t]*)// SOLUTION (?P<hint>[^\n]*)\n.*?^[ \t]*// END[^\n]*\n",
    re.MULTILINE | re.DOTALL,
)


def stub(source: str) -> str:
    def replace(match: re.Match[str]) -> str:
        indent = match.group("indent")
        if indent == "":
            # A top-level block is a helper function in the reference solution.
            # Learners write their own, so it disappears from the stub.
            return ""
        hint = match.group("hint").replace("\\", "\\\\").replace('"', '\\"')
        return f'{indent}todo as "{hint}"\n'

    return BLOCK.sub(replace, source)


def chapter_of(path: Path) -> int | None:
    m = re.match(r"ch(\d\d)_", path.name)
    return int(m.group(1)) if m else None


def copy_if(src: Path, dst: Path, overwrite: bool, transform=None) -> bool:
    if dst.exists() and not overwrite:
        return False
    dst.parent.mkdir(parents=True, exist_ok=True)
    text = src.read_text()
    dst.write_text(transform(text) if transform else text)
    return True


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--force", action="store_true")
    parser.add_argument("--chapter", type=int)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()

    # Project-level files are always kept in sync: learners never edit them.
    for name in ["gleam.toml", "manifest.toml"]:
        copy_if(SOLUTIONS / name, EXERCISES / name, overwrite=True)

    written, missing = [], []
    for src in sorted((SOLUTIONS / "src").rglob("*")):
        if not src.is_file():
            continue
        rel = src.relative_to(SOLUTIONS)
        dst = EXERCISES / rel
        ch = chapter_of(src)
        overwrite = args.force or (args.chapter is not None and ch == args.chapter)
        if args.check:
            if not dst.exists():
                missing.append(str(rel))
            continue
        if copy_if(src, dst, overwrite, stub if src.suffix == ".gleam" else None):
            written.append(str(rel))

    # Tests and the runner always match the solutions.
    for src in sorted((SOLUTIONS / "test").rglob("*")):
        if src.is_file():
            rel = src.relative_to(SOLUTIONS)
            if args.check:
                if not (EXERCISES / rel).exists():
                    missing.append(str(rel))
                continue
            copy_if(src, EXERCISES / rel, overwrite=True)

    readme = EXERCISES / "README.md"
    if not readme.exists() and not args.check:
        readme.write_text(
            "# Gleamings exercises\n\n"
            "This is your workspace. Edit the files in `src/`, replacing each\n"
            "`todo` with working code, and run `../gleamings` (or `./gleamings`\n"
            "from the repository root) to check your progress.\n\n"
            "Don't edit `test/`: those files are the spec.\n"
        )

    if args.check:
        if missing:
            print("Missing exercise files:\n  " + "\n  ".join(missing))
            return 1
        print("exercises/ is complete.")
        return 0

    gleam_files = [str(EXERCISES / p) for p in written if p.endswith(".gleam")]
    if gleam_files and shutil.which("gleam"):
        subprocess.run(["gleam", "format", *gleam_files], check=False)

    for path in written:
        print(f"  wrote exercises/{path}")
    if not written:
        print("  nothing to do (existing exercise files are never overwritten "
              "without --force or --chapter)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
