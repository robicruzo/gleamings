#!/usr/bin/env bash
# Check that every piece of code in the book is real:
#
#  * every project under listings/ compiles, is formatted, and passes its tests
#  * every project under a `broken/` folder FAILS to compile, and its compiler
#    error is saved to output.txt so the book can show the real message
#  * projects containing a `.capture` file are run, and their output is saved
#    to output.txt (or, if the file lists `outfile|args` lines, once per line)
#  * projects containing a `.expect-test-failure` file must have failing tests;
#    the test output is saved to output.txt
#  * every reference solution passes its exercise tests
#  * the generated exercises compile
#  * the book builds

set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

failures=0
pass() { printf '  \033[32mok\033[0m   %s\n' "$1"; }
fail() { printf '  \033[31mFAIL\033[0m %s\n' "$1"; failures=$((failures + 1)); }

echo "Listings"
# Erlang's logger stamps crash reports with the current time. Replace it with
# a fixed one so captured output doesn't change on every run.
stable() {
  sed -E 's/^(=[A-Z ]+REPORT==== )[0-9]+-[A-Za-z]+-[0-9]+::[0-9:.]+ ===/\11-Jan-2026::12:00:00.000000 ===/'
}

while IFS= read -r toml; do
  dir="$(dirname "$toml")"
  rel="${dir#"$ROOT"/}"
  if [[ "$dir" == */broken/* ]]; then
    if out="$(cd "$dir" && gleam build 2>&1)"; then
      fail "$rel compiled, but it is supposed to show a compile error"
    else
      printf '%s\n' "$out" | sed -n '/^error/,$p' | sed "s|$dir/||g" > "$dir/output.txt"
      pass "$rel (fails to compile, as intended)"
    fi
    continue
  fi

  if ! out="$(cd "$dir" && gleam format --check src $( [ -d test ] && echo test ) 2>&1)"; then
    fail "$rel is not formatted (run gleam format)"; printf '%s\n' "$out"; continue
  fi
  if ! out="$(cd "$dir" && gleam build 2>&1)"; then
    fail "$rel does not compile"; printf '%s\n' "$out" | sed -n '/^error/,$p'; continue
  fi
  # Warnings from dependencies (under build/packages) are not ours to fix.
  if printf '%s' "$out" | grep -A1 '^warning' | grep '┌─' | grep -vq '/build/packages/'; then
    fail "$rel compiles with warnings"; printf '%s\n' "$out" | sed -n '/^warning/,/^$/p'; continue
  fi
  if [ -f "$dir/.expect-test-failure" ]; then
    if out="$(cd "$dir" && gleam test 2>&1)"; then
      fail "$rel tests passed, but this listing is supposed to show a failure"; continue
    fi
    printf '%s\n' "$out" | sed 's/\x1b\[[0-9;]*m//g' | sed -n '/Running/,$p' | sed '1d' > "$dir/output.txt"
    pass "$rel (tests fail, as intended)"
    continue
  fi
  if ls "$dir"/test/*_test.gleam >/dev/null 2>&1; then
    if ! out="$(cd "$dir" && gleam test 2>&1)"; then
      fail "$rel tests fail"; printf '%s\n' "$out" | tail -20; continue
    fi
  fi
  if [ -f "$dir/.capture" ]; then
    if [ -s "$dir/.capture" ]; then
      # Each line is `output-file|arguments`.
      while IFS='|' read -r outfile args; do
        [ -z "$outfile" ] && continue
        (cd "$dir" && eval "gleam run --no-print-progress -- $args" 2>&1 < /dev/null) | stable > "$dir/$outfile"
      done < "$dir/.capture"
    else
      (cd "$dir" && gleam run --no-print-progress 2>&1 < /dev/null) | stable > "$dir/output.txt"
    fi
  fi
  pass "$rel"
done < <(find "$ROOT/listings" -name gleam.toml -not -path '*/build/*' | sort)

echo
echo "Solutions"
if out="$(cd solutions && gleam format --check src test 2>&1 && gleam test 2>&1)"; then
  pass "$(printf '%s' "$out" | tail -1 | sed 's/\x1b\[[0-9;]*m//g')"
else
  fail "solutions"; printf '%s\n' "$out" | tail -30
fi
if out="$(cd solutions && gleam run -m gleamings list 2>/dev/null)"; then
  printf '%s\n' "$out" | grep -q 'Overall' && pass "runner reports progress" || fail "runner"
fi

echo
echo "Exercises"
python3 tools/sync_exercises.py >/dev/null
if out="$(cd exercises && gleam build 2>&1)"; then pass "exercise stubs compile"
else fail "exercise stubs"; printf '%s\n' "$out" | sed -n '/^error/,$p'; fi

echo
echo "Book"
if out="$(mdbook build book 2>&1)"; then
  if printf '%s' "$out" | grep -qi 'error\|warn'; then fail "mdbook output has warnings"; printf '%s\n' "$out"
  else pass "mdbook build"; fi
else fail "mdbook build"; printf '%s\n' "$out"; fi

echo
if [ "$failures" -eq 0 ]; then
  printf '\033[32mEverything checks out.\033[0m\n'
else
  printf '\033[31m%d problem(s).\033[0m\n' "$failures"
  exit 1
fi
