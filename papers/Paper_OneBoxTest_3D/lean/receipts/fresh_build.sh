#!/bin/bash
# Compiles this package from nothing in a new folder. Usage: fresh_build.sh PACKAGE_DIR NEW_DIR > build.txt
# Only the files of the package are copied. Mathlib and its dependencies are taken from PACKAGE_DIR/.lake/packages, already compiled ("lake exe cache get").
# The complete output stays in NEW_DIR/build.log. Printed here: one line per module, the axioms, every line with "error" or "sorry", and the number of warnings per file.
export PATH=$HOME/.elan/bin:$PATH
P=$(readlink -f "$1") || exit 64
[ -e "$2" ] && { echo "$2 exists already" >&2; exit 65; }
mkdir -p "$2/.lake" "$2/OneBox" || exit 73; F=$(readlink -f "$2")
L="Haar3.lean OneBox.lean $(sed -n 's/^import OneBox\.\(.*\)$/OneBox\/\1.lean/p' "$P/OneBox.lean" | tr '\n' ' ')Statement.lean CheckStatement.lean StatementLimit.lean CheckLimit.lean"
for f in lean-toolchain lakefile.toml lake-manifest.json $L; do cp "$P/$f" "$F/$f" || exit 74; done
ln -s "$(readlink -f "$P/.lake/packages")" "$F/.lake/packages"
cd "$F" || exit 71
date -u '+%F %T UTC'; lean --version; echo "fresh folder: this package and Mathlib only"; sha256sum $L
lake build > build.log 2>&1; c=$?
grep -E '^(✔|⚠|ℹ|✖|info: |Build )|error|sorry' build.log
echo "warnings (linter, deprecated names):"; grep -o '^warning: [^:]*' build.log | sort | uniq -c
echo "exit code $c"; date -u '+%F %T UTC'; exit $c
