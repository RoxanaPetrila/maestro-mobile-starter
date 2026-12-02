# How an AI agent works in this repo

This repo is set up so an AI coding agent (Claude Code) can write mobile tests
**with** a human, safely. The agent does the legwork: reading code, exploring
the app on a device, writing the flow, running it again and again. The human
keeps every decision that matters.

Four things make that work:

1. **Instructions the agent reads first**: [CLAUDE.md](../CLAUDE.md)
   (also linked from [AGENTS.md](../AGENTS.md) for other agents).
2. **A skill**: a step-by-step procedure for one job,
   [writing-maestro-tests](../.claude/skills/writing-maestro-tests/SKILL.md).
3. **Tools**: the Maestro MCP server, so the agent can see and drive a phone,
   plus plugins.
4. **Notes for the next session**: what the agent learned, kept for next time.

## The flow, and where the human says yes

```mermaid
flowchart TD
    A[Sync the repos] --> B[Ask: what should the test cover?]
    B --> C{An existing test<br/>already covers it?}
    C -- yes --> C1[Human decides:<br/>extend it, or something else]
    C -- no --> D[Find where the feature lives<br/>in the app code]
    C1 --> D
    D --> E{Fresh test build<br/>installed?}
    E -- no --> E1[Human: OK to build?] --> E2[Build, install,<br/>undo temporary edits]
    E -- yes --> F
    E2 --> F[New branch]
    F --> G[Explore the screens on the device<br/>with the Maestro MCP]
    G --> H{Every element has<br/>a reliable selector?}
    H -- no --> H1[STOP. Human: OK to add<br/>this one test id line?]
    H -- yes --> I
    H1 --> I[Write the flow]
    I --> J[Human: OK to run?<br/>Who runs it?]
    J --> K[Run until 5 passes in a row<br/>on Android AND iOS<br/>+ 5 in CI / cloud, if the project has it]
    K --> L[Human reviews the flow<br/>and the results table]
    L --> M[Human: OK to commit?<br/>OK to push and open the PR?]

    classDef human fill:#fde68a,stroke:#b45309,color:#000
    class C1,E1,H1,J,L,M human
```

The yellow boxes are the human's decisions. The rules in both
[CLAUDE.md](../CLAUDE.md) and the skill tell the agent to stop at each one and
wait for a yes.

## The skill

A skill is a Markdown file with a procedure the agent follows when a job
comes up. Here, `/writing-maestro-tests` takes a test from "nothing installed"
to "ready for a PR" in 13 steps. It makes the agent:

- look for an existing test before writing a new one;
- check the installed build instead of trusting it;
- prefer test ids, and stop to ask when one is missing;
- prove the test by the [definition of done](definition-of-done.md);
- ask before every step that can't be undone.

Because the procedure is written down, every test is made the same way,
whoever (or whatever) writes it.

## The Maestro MCP server

MCP (Model Context Protocol) lets an agent use outside tools. Maestro ships an
MCP server (`maestro mcp`, set up in [.mcp.json.example](../.mcp.json.example)).
With it, the agent can:

- `list_devices`: see which emulators and simulators are running;
- `inspect_screen`: read what's on the screen (ids, texts, positions), to
  pick selectors from facts, not guesses;
- `take_screenshot`: look at the screen;
- `run`: run a flow, or a few steps, on a device.

So the agent explores the real app before writing a test, the way a tester
would.

## Plugins

Plugins add ready-made skills and tools to the agent. Examples that help in a
test repo:

- **code review**: a second, fresh look at a change before the PR;
- **planning and debugging procedures**: brainstorm → plan → build, and
  "find the cause before fixing" when a test fails;
- **browser tools**: for web tests next to the mobile ones.

## Notes for the next session

An agent forgets everything when a session ends. So it keeps short notes,
outside the repo, that the next session reads first:

- **what it learned**: "this selector doesn't work on iOS", "this screen loads
  late on the emulator";
- **decisions the human made, and why**: "we use tags instead of separate
  test suites, so every flow runs on its own";
- **how the human likes to work**: "ask before running tests", "show the diff
  before committing";
- **where we stopped**: open branches, PRs, the next test to write.

**Never in notes:** passwords, tokens, keys, or personal data.

The notes are personal to whoever works with the agent, so they are not part
of this repo.
