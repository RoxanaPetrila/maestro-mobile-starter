# Maestro mobile starter kit

A mobile UI test framework for Android and iOS, built with
[Maestro](https://maestro.dev) and **designed from the start for an AI agent
and a human to build tests together**: the agent explores the app, writes the
test and proves it is stable; the human makes every decision that matters and
approves what gets merged.

Made by Roxana Morgociu.

## What this shows

- **Mobile test automation.** Maestro flows that run on Android and iOS from
  the same files, with clear rules for selectors, platform differences and test
  data. See [the test rules](tests/mobile/README.md) and
  [the example flows](tests/mobile/app/flows/).
- **Designing and maintaining a framework.** A folder layout that grows by
  feature, shared subflows so every test runs on its own, tags, a
  [definition of done](docs/definition-of-done.md),
  [habits for a healthy suite](docs/maintaining.md) (naming, flaky tests,
  platform differences), a [test build checklist](docs/mobile-builds.md),
  and [checks](scripts/) to run before every PR.
- **Working with AI agents.** [Instructions the agent reads first](CLAUDE.md),
  [a skill](.claude/skills/writing-maestro-tests/SKILL.md): a 13-step
  procedure for taking a new test from idea to PR, the Maestro MCP server so the agent can see
  and drive a phone, notes kept for the next session, and the points where a
  human must say yes. See [how it all fits together](docs/ai-workflow.md).

> **Status:** the example flows have **not run against a real app yet**: they
> pass Maestro's syntax check, and every app-specific value is a placeholder.
> A demo on an open-source app is planned.

## Design decisions

- **Maestro**: one set of readable YAML flows for Android and iOS, fast to
  write and to review, and it comes with an MCP server so an AI agent can see
  and drive the phone.
- **Test ids first**: tests find elements by stable ids, not by text or
  position, so they survive redesigns, translations and changing data.
- **5 passes in a row, on both platforms**: one pass can be luck. A test only
  counts when it is proven stable on Android AND iOS (and in CI or the cloud,
  when the project has them). See the [definition of done](docs/definition-of-done.md).
- **A human approves every step that matters**: running tests, changing app
  code, committing, opening PRs. The agent does the legwork; people keep the
  decisions.
- **The agent's notes stay outside the repo**: it remembers what it learned
  between sessions, but notes never end up in the code or on GitHub.

## How it's organised

```
CLAUDE.md                     instructions for AI agents (AGENTS.md points here)
.mcp.json.example             Maestro MCP setup for the agent
.claude/skills/
  writing-maestro-tests/      the skill: a new test, from idea to PR
docs/
  definition-of-done.md       5 passes in a row on Android AND iOS, then review
  ai-workflow.md              how the agent and the human work together
  maintaining.md              naming, tags, flaky tests, platform differences
  mobile-builds.md            making a test build for the emulator / simulator
scripts/
  check.sh                    Maestro syntax of every flow + every docs link
tests/mobile/
  README.md                   the test rules, and how to run the tests
  app/
    subflows/                 clean start, first-run popups
    flows/<feature>/          the tests, one file per user journey
```

## Using it on a new app

1. Find every placeholder and replace it with your app's values:
   ```bash
   grep -rn "replace:" .
   ```
2. Copy the example files and fill them in. Both copies are git-ignored:
   ```bash
   cp tests/mobile/app/.env.example tests/mobile/app/.env
   ```
   ```bash
   cp .mcp.json.example .mcp.json
   ```
3. Make and install a test build: [docs/mobile-builds.md](docs/mobile-builds.md).
4. Run the checks, then the tests ([how to run](tests/mobile/README.md#how-to-run)):
   ```bash
   scripts/check.sh
   ```

## Working with an AI agent

Open the repo in Claude Code and run `/writing-maestro-tests`. The agent reads
[CLAUDE.md](CLAUDE.md), follows [the skill](.claude/skills/writing-maestro-tests/SKILL.md),
and stops for your yes before it runs a test, changes app code, commits or
opens a PR. [docs/ai-workflow.md](docs/ai-workflow.md) shows the whole flow.

---

© 2026 Roxana Morgociu. All rights reserved. Shared for viewing only; please don't copy or reuse without permission.
