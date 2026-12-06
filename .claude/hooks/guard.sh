#!/bin/bash
# PreToolUse hook: Claude Code sends the tool call as JSON on stdin.
# Exit 2 blocks the call. The stderr text goes back to Claude.
# Without jq every field below reads empty and the script exits 0, which lets every call through.
if ! command -v jq >/dev/null; then
  echo "guard.sh: jq is not installed, so every call is blocked. Install jq." >&2
  exit 2
fi
input=$(cat)
tool=$(jq -r '.tool_name' <<<"$input")
cmd=$(jq -r '.tool_input.command // empty' <<<"$input")
file=$(jq -r '.tool_input.file_path // empty' <<<"$input")

if [ "$tool" = "Bash" ]; then
  if grep -Eq "(^|[;&|( /'\"])(rm|rmdir|unlink|shred)( |\$)|-delete|git +clean|git +reset +--hard|git +checkout +--|rmtree|os\\.remove" <<<"$cmd"; then
    echo "guard.sh: deleting is blocked. Show the user the command and let them run it." >&2
    exit 2
  fi
fi

if [ "$(basename "$file" 2>/dev/null)" = ".env" ] || grep -Eq '(^|[ /])\.env( |$)' <<<"$cmd"; then
  echo "guard.sh: .env is off limits. Ask the user for the value you need." >&2
  exit 2
fi

exit 0
