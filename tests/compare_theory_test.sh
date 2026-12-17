#!/usr/bin/env bash
# Build Localized_Record_Theory_Test on the stock tree and on the private tree, with the theory
# export, and compare: the files Theory_Test.IDENTIFIER.out and the theory exports (theory/**) of
# Theory_Test, without serial numbers, references to them and command ids, which differ from run
# to run.
# Usage: compare_theory_test.sh [BUILD_OPTION ...]   (for example -o threads=8)
set -euo pipefail

tests="$(cd "$(dirname "$0")" && pwd)"
repo="$(dirname "$tests")"
session=Localized_Record_Theory_Test
work="$(mktemp -d "${TMPDIR:-/tmp}/localized_record_theory_test.XXXXXX")"

ids=()
for tree in "$repo"/worktrees/Isabelle2026-localized_record-stock \
    "$repo"/worktrees/Isabelle2026-localized_record; do
  isabelle="$tree/bin/isabelle"
  id="$(env -u ISABELLE_SETTINGS_PRESENT "$isabelle" getenv -b ISABELLE_IDENTIFIER)"
  ids+=("$id")
  env -u ISABELLE_SETTINGS_PRESENT "$isabelle" build -o export_theory "$@" -d "$tests/Theory" \
    "$session"
  env -u ISABELLE_SETTINGS_PRESENT "$isabelle" export -d "$tests/Theory" -O "$work/$id" \
    -x "$session.Theory_Test:theory/**" "$session"
  find "$work/$id" -type f -exec perl -pi -e 's/\x06(serial|ref|id)=[0-9]+//g' {} +
done

status=0
diff -r "$work/${ids[0]}" "$work/${ids[1]}" > "$work/export.diff" || status=1
diff "$tests/Theory/Theory_Test.${ids[0]}.out" "$tests/Theory/Theory_Test.${ids[1]}.out" \
  > "$work/out.diff" || status=1
if [ "$status" = 0 ]; then
  echo "same: the written files and the theory exports ($work)"
else
  echo "DIFFERENT: see $work/export.diff and $work/out.diff"
fi
exit "$status"
