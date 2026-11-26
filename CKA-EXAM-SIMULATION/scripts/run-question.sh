#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
[[ ${1:-} =~ ^([1-9]|1[0-7])$ ]] || { echo 'Usage: script NUMBER (1-17)'; exit 2; }
printf -v n '%02d' "$1"
d=(Question-"$n"-*)
bash "${d[0]}/setup.bash"
cat "${d[0]}/question.md"
