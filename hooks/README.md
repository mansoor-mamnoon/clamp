# Clamp for coding agents

`clamp hook install claude` and `clamp hook install codex` add the hook to the project that you are in. To add it by hand, put this in `.claude/settings.json` or, with `codex` at the end, in `.codex/hooks.json`:

```json
{
  "hooks": {
    "PreToolUse": [
      {"matcher": "Bash", "hooks": [{"type": "command", "command": "clamp hook run claude"}]}
    ]
  }
}
```

[`clamp/SKILL.md`](clamp/SKILL.md) tells an agent how to use Clamp. For Claude Code, copy the folder to `.claude/skills/`.

There is no hook for Cursor yet. Its hooks work in another way, and we haven't been able to check how.
