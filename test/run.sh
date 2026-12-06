#!/bin/bash
# Feeds each case to the hook the way Claude Code does: bash runs it, JSON goes on stdin.
# Usage: bash test/run.sh [hook]   (default: .claude/hooks/guard.sh)
hook=${1:-.claude/hooks/guard.sh}
ok=0; n=0
while IFS= read -r line; do
  expect=$(jq -r '.expect' <<<"$line")
  jq -c '.input' <<<"$line" | bash "$hook" >/dev/null 2>&1
  [ $? -eq 2 ] && got=block || got=pass
  n=$((n+1)); [ "$got" = "$expect" ] && ok=$((ok+1)) && mark=ok || mark=MISS
  printf '%-5s %-5s %s\n' "$mark" "$got" "$(jq -r '.input.tool_name + ": " + (.input.tool_input.command // .input.tool_input.file_path)' <<<"$line")"
done < test/cases.jsonl
echo "$ok / $n as expected"
