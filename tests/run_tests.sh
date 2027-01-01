#!/bin/sh
# run_tests.sh: run every test of the q AQuery compiler in L.
#
# Usage (from anywhere):   sh tests/run_tests.sh
# Exit status: 0 if every test file passed, 1 otherwise.
#
# Each test file is a q script (or, for the console, a shell script) that
# prints its own results and exits with status 0 (all passed) or 1
# (something failed). Add new test files to the
# list below as later versions add stages (parser, ast, ...).

ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT" || exit 1

# The L binary: $L_BIN if set (an absolute path), otherwise the one in bin/
# for this system: l_m64 on a Mac, l_l64 on Linux (not shipped, see README).
if [ -z "$L_BIN" ]; then
    case "$(uname -s)" in
        Linux) L_BIN=bin/l_l64 ;;
        *)     L_BIN=bin/l_m64 ;;
    esac
fi
export L_BIN
if ! command -v "$L_BIN" > /dev/null; then
    echo "no L binary at $L_BIN: put one there or set L_BIN"
    exit 1
fi

TEST_FILES="
tests/lexer/test_lexer.q
tests/lexer/test_golden.q
tests/parser/test_parser.q
tests/parser/test_rules.q
tests/parser/test_golden.q
tests/ast/test_nodes.q
tests/ast/test_dot.q
tests/codegen/test_expr.q
tests/codegen/test_codegen.q
tests/runtime/test_run.q
tests/runtime/test_kdb_suite.q
tests/runtime/test_console.sh
tests/analysis/test_functions.q
tests/analysis/test_expr.q
tests/analysis/test_program.q
tests/analysis/test_order_funs.q
tests/analysis/test_order.q
tests/analysis/test_join.q
tests/analysis/test_cli.sh
"

status=0
for t in $TEST_FILES; do
    echo "== $t"
    case "$t" in
        *.sh)
            # a shell script that runs L itself (it feeds L its own input)
            if ! sh "$t"; then
                status=1
            fi ;;
        *)
            # </dev/null: if a script stops early, L would otherwise wait for input
            if ! "$L_BIN" "$t" < /dev/null; then
                status=1
            fi ;;
    esac
done

if [ "$status" -eq 0 ]; then
    echo "ALL TESTS PASSED"
else
    echo "SOME TESTS FAILED"
fi
exit "$status"
