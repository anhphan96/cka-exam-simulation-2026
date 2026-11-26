#!/usr/bin/env bash
set -euo pipefail
k(){ kubectl "$@"; }
ns(){ k create ns "$1" --dry-run=client -o yaml | k apply -f -; }
check(){ if "$@" >/dev/null 2>&1; then echo "PASS: $*"; ((pass+=1)); else echo "FAIL: $*"; ((fail+=1)); fi; }
eq(){ [[ "$1" == "$2" ]]; }
j(){ k "$@"; }
