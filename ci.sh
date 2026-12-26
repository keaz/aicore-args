#!/bin/sh
# Checks the package: format, types, tests, example and memory.
# `AIC` names the compiler. Without it, this is `aic`.
set -eu
cd "$(dirname "$0")"
AIC="${AIC:-aic}"

"$AIC" fmt . --check
"$AIC" check .
"$AIC" test .

# Only a program with arguments shows what `parse_env` reads.
expect() {
    wanted="$1"
    shift
    echo "run examples/cli_flags.aic $*"
    found="$("$AIC" run examples/cli_flags.aic --propagate-exit-code --check-leaks -- "$@" 2>&1)" || found="$found ($?)"
    if [ "$found" != "$wanted" ]; then
        printf 'expected:\n%s\nfound:\n%s\n' "$wanted" "$found" >&2
        exit 1
    fi
}
expect "hihi"
expect "ABABAB X Y" -u -n 3 --word ab x y
expect "error: --times expects an integer, found 'x'
usage: cli_flags [options] [extra...]
run 'cli_flags --help' for more information (2)" --times x
