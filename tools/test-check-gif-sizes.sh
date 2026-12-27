#!/usr/bin/env bash
set -eu
checker="$(cd "$(dirname "$0")" && pwd)/check-gif-sizes.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
export WARN_MB=2 FAIL_MB=5
failures=0
check() {
  expected=$1
  label=$2
  shift 2
  result=0
  bash "$checker" "$@" >output || result=$?
  if [ "$result" != "$expected" ] || [ "$(awk 'NR==1 {print $1}' output)" != "$label" ]; then
    echo "FAIL: $file ${1:-scan}"
    failures=$((failures+1))
  else
    echo "PASS: $file ${1:-scan}"
  fi
}
for file in 'demo file.gif' demo.GIF demo.GiF; do
  dd if=/dev/zero of="$file" bs=1048576 count=6 2>/dev/null
  check 1 FAIL
  check 1 FAIL "$file"
  rm "$file"
done
file=notes.txt
dd if=/dev/zero of="$file" bs=1048576 count=6 2>/dev/null
check 0 ''
check 0 '' "$file"
file=limit.gif
dd if=/dev/zero of="$file" bs=1048576 count=2 2>/dev/null
check 0 ok
dd if=/dev/zero of="$file" bs=1048576 count=5 2>/dev/null
check 0 WARN
exit "$failures"
