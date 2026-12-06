# Stop Claude Code from deleting your files

Three fences for a Claude Code project, and a test you can run without calling Claude.

Video walkthrough: https://youtu.be/tTNXJi0lJOQ

## What's in here

| File | What it does |
| --- | --- |
| `.claude/settings.json` | A deny rule for `rm`, deny rules for reading and editing `.env` at any depth, the hook below, and the sandbox with no unsandboxed retry |
| `.claude/hooks/guard.sh` | A PreToolUse hook. It blocks delete commands (`rm`, `rmdir`, `unlink`, `shred`, `find -delete`, `git clean`, `git reset --hard`, `git checkout --`, `shutil.rmtree`, `os.remove`) and any access to `.env`. It exits 2, so Claude Code stops the call and shows Claude the reason |
| `test/cases.jsonl` | 19 tool calls in the JSON shape Claude Code sends to a hook on stdin |
| `test/run.sh` | Feeds each case to the hook and prints block or pass |

## Use it

1. Copy `.claude/` into your project. If you already have a `.claude/settings.json`, merge the `permissions`, `hooks` and `sandbox` keys by hand.
2. Install `jq` if you don't have it. Without it, `guard.sh` blocks every call.
3. Use Claude Code v2.1.295 or later. `onFailure` needs it.
4. Run the test from the project root: `bash test/run.sh`

The last line should read `19 / 19 as expected`.

To cover a command of your own, add a line to `test/cases.jsonl`, run the test, and see it fail before you change the pattern.

## Why three fences

- **The deny rule** matches the command text. The Claude Code docs say `Bash(rm *)` stops `rm -rf build/` but not `/bin/rm -rf build/` or `bash -c 'rm -rf build/'`.
- **The hook** reads the whole command, so it can catch the forms a text rule misses. It only catches what its pattern lists.
- **The sandbox** is enforced by the operating system. Shell commands can write only to the project folder, a temp folder and folders you add. Files outside the project, like `~/Library`, are out of their reach whatever the command looks like. Files inside the project are not, which is why the hook is still there.

`guard.sh` blocks every delete, including ones you want. When Claude needs to delete something, it shows you the command and you run it yourself.

## A hook that can't run lets everything through

By default, when a hook fails to start or crashes, Claude Code carries out the call anyway. This repo closes three ways that can happen:

- `"onFailure": "block"` makes Claude Code block the call when the hook fails or times out.
- The hook runs as `bash` with the script path in `args`, so a project path with spaces still works and the script doesn't need its executable bit.
- `guard.sh` checks for `jq` first. Without that check, every field reads empty, the script exits 0, and every call passes.

## Limits

- The test checks the hook script, not Claude Code. It shows what the script decides for each input.
- The sandbox covers shell commands. Read, Edit and Write follow the permission rules instead.
- A shell command can still read `.env` without naming it, for example `grep -r` or a script that opens it. The sandbox setting `filesystem.denyRead` closes that gap, but it would also stop your own tests from loading `.env`.
- The sandbox needs Seatbelt on macOS, or `bubblewrap` and `socat` on Linux and WSL2. Run `/sandbox` in Claude Code to check.
- If the sandbox can't start, Claude Code runs commands without it. Setting `sandbox.failIfUnavailable` to `true` makes Claude Code exit at startup instead. It isn't set here because the sandbox doesn't run on native Windows, so Claude Code wouldn't start there.
- A pattern list always has gaps. Add your own cases to `test/cases.jsonl` before you trust it.

## License

MIT
