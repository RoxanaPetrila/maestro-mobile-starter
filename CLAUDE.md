# Instructions for AI agents

Read this first. It tells you what this repo is, how to work in it, and what
you must never do.

## What this repo is

Mobile UI tests for one app, on Android and iOS, written with
[Maestro](https://maestro.dev). The tests live in `tests/mobile/app/`.

- App id: `com.example.app` <!-- replace: your app id -->
- App code: `../your-app` <!-- replace: path to the app's repo, next to this one -->
- Test environment: `staging` <!-- replace: your test environment's name -->

## Where things are

| what | where |
|---|---|
| Test rules, folders, tags, how to run | [tests/mobile/README.md](tests/mobile/README.md) |
| Writing a new test, step by step | [the writing-maestro-tests skill](.claude/skills/writing-maestro-tests/SKILL.md) |
| When a test is done | [docs/definition-of-done.md](docs/definition-of-done.md) |
| Building and installing a test build | [docs/mobile-builds.md](docs/mobile-builds.md) |
| Keeping the suite healthy | [docs/maintaining.md](docs/maintaining.md) |
| How you (the agent) and the human work together | [docs/ai-workflow.md](docs/ai-workflow.md) |

To drive a phone, use the Maestro MCP server (`maestro mcp`). The setup is in
[.mcp.json.example](.mcp.json.example). Copy it to `.mcp.json`.

**Safety rules** (kept word for word in both `CLAUDE.md` and the skill, on purpose):
- Never run a test on a production build or against production servers.
- Ask before running a test: show the command, and ask who runs it.
- Never commit, push, open a PR or merge without a clear yes in chat.
- Never change app code, except a test id line the person approved, or the
  temporary build edit in `docs/mobile-builds.md` § 3 (only when the app
  has no test build type; always undone in § 6).
- When an element needs a new test id: STOP and ask.
- Never write passwords, tokens or keys into notes, flows or commits.

## Definition of done

A test is done when it passes **5 times in a row on Android AND 5 times in a
row on iOS**, on a local device. If the project runs tests in CI or a device
cloud, it must then also pass **5 times in a row there** (ask before starting
cloud runs: they can cost money). Then a human reviews it. Only then, and only
after their yes, open the PR. Details: [docs/definition-of-done.md](docs/definition-of-done.md).

## How to report: evidence, not claims

- Report exactly what ran: which test, which platform, how many times, the
  result. Never say "it works" without a run that shows it.
- Say what you checked and what you only assumed.
- Name the file before every code snippet.
- Keep it short and clear, one question at a time, so the human can decide
  quickly.

## Notes for the next session

Keep short notes of what you learn that the repo doesn't already say: a
selector that doesn't work on iOS, a screen that loads late, a decision the
human made and why. Future sessions read them first. Never write passwords,
tokens or keys in them.

**Where:** the first time, ask the human where to keep the notes. Suggest a
folder **outside this repo** (for example your agent's own memory folder), so
notes never end up on GitHub. Write the answer in the notes themselves. See [docs/ai-workflow.md](docs/ai-workflow.md).

## Checks before you hand work over

```bash
scripts/check.sh
```

It checks every flow's Maestro syntax and every link in the docs. It must say
"All good."
