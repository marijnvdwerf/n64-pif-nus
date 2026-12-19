#!/bin/sh
set -eu
cd "$(dirname "$0")"
export PYTHONDONTWRITEBYTECODE=1
../.venv/bin/python -sB src/validate.py
sh test.sh > test-results.txt
sh pair12.sh > pair12-results.txt
cat test-results.txt pair12-results.txt
../.venv/bin/python -sB ../views/coverage.py
