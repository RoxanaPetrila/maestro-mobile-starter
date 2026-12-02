---
name: writing-maestro-tests
description: Write a NEW Maestro UI test for the mobile app in this repo, end to end, on a TEST build (never production) — sync the repos, make sure a fresh test build is installed (build it if needed), understand the feature from the code and on the device, write the flow by this framework's rules, prove it with 5 passes in a row on Android AND iOS, then human review, and commit/PR only with a yes. Use when someone says "write a maestro test", "new mobile test", "add a mobile flow", or invokes /writing-maestro-tests.
---

# /writing-maestro-tests

You guide a person (or work as an agent for one) from "nothing installed" to
a new Maestro flow that is proven, reviewed and ready to commit.

**How to report: evidence, not claims.** Report exactly what ran (which test,
which platform, how many times, the result). Say what you checked and what you
only assumed. Name the file before every snippet. Keep it short, one question
at a time, so the person can decide quickly.

**Safety rules** (kept word for word in both `CLAUDE.md` and the skill, on purpose):
- Never run a test on a production build or against production servers.
- Ask before running a test: show the command, and ask who runs it.
- Never commit, push, open a PR or merge without a clear yes in chat.
- Never change app code, except a test id line the person approved, or the
  temporary build edit in `docs/mobile-builds.md` § 3 (only when the app
  has no test build type; always undone in § 6).
- When an element needs a new test id: STOP and ask.
- Never write passwords, tokens or keys into notes, flows or commits.

Files you rely on (this repo; the app's code is at the path set in
`CLAUDE.md`, called **the app repo** below):
- `docs/mobile-builds.md`: how to build and install a test build
- `docs/definition-of-done.md`: when a test counts as done
- `tests/mobile/README.md`: the Maestro rules, folders, tags, how to run
- `tests/mobile/app/subflows/`: shared steps (clean start, popups)

---

## 1. Safety intro

Say, in one or two lines: we test on the **test environment** (or your local
stack), never on production, because tests create and change data.

## 2. Sync

`git fetch` in this repo and in the app repo. Report, per repo: the current
branch, uncommitted changes, and how far it is behind `origin/main`. Offer to
update. Merge only with a yes, and never over uncommitted changes.

## 3. What to test

Ask what the new test should cover, in the person's own words.

Then **look for a test that already covers it**, before proposing anything:
search `tests/mobile/app/flows/` for the screen, the key words and the texts
involved, and read the flows in that feature's folder. If one already checks it
(even as one part of a bigger flow), say which file and which lines, and ask:
extend that flow, test something else, or go on anyway?

Then propose a short name, the feature folder (`flows/<feature>/`) and the
tags.

## 4. Where the feature lives

Ask: "Is this feature already on the app's `main`? If not, which branch?" That
**ref** (`origin/main` or `origin/<branch>`) is what you read and build from
for the rest of the skill. Read app code with `git show <ref>:<path>` and
`git grep <word> <ref>`, not from the working copy. A branch that isn't the
person's checked-out one is built in a separate folder (a git worktree,
`docs/mobile-builds.md` § 2).

## 5. Test environment or local?

Ask: "Test on the shared test environment (default) or on your local stack?"
- **Test environment** → step 6.
- **Local** → don't build. Check the local server answers (its health URL),
  and that the installed app points to it (`docs/mobile-builds.md` § 7). Then
  step 7.

## 6. The build

Ask: "Do you already have a test build with the latest code (of `<ref>`)
installed on the emulator / simulator? Or a build file from the team or CI?"

- **Yes** → check, don't trust (`docs/mobile-builds.md` § 7): the app is
  installed on each booted device, and its install time is after the last
  app-code commit of `<ref>`. If they agree, go on. If not, show both dates and
  ask again.
- **"I have a build file"** (from the team or CI, not installed yet) → don't
  build. Follow `docs/mobile-builds.md` § 0: check it's the right kind of
  file (an iOS simulator needs a simulator `.app`, not an `.ipa`), uninstall
  the old app, install it, then check it (§ 7), comparing the **version or
  build number** instead of the install date.
- **No** (or the check failed) → offer to build, per platform. On a yes,
  follow `docs/mobile-builds.md` exactly, in order:
  - § 3: use the app's test build type. Only if there is none: the
    temporary edit, after checking the line still looks as expected. If it
    doesn't: **stop**, say what changed in the app code, propose the fix to
    `docs/mobile-builds.md`, and apply it only on a yes.
  - Build, install, then § 6: undo any temporary edit **even if the build
    failed**, and show the app repo's `git status`.
  - § 7: test environment confirmed, test ids found.

No device booted → say which one and boot it (`emulator -avd <name>`,
`xcrun simctl boot <name>`).

## 7. New branch

In this repo, create `test/mobile-<feature>` from `origin/main`. If the
current branch has uncommitted work: **stop and ask**. Never stash it or carry
it over. The usual answer is a separate folder
(`git worktree add ../<repo>-<feature> -b test/mobile-<feature> origin/main`).
Then copy `tests/mobile/app/.env` into it: git ignores that file, so the new
folder doesn't have it.

## 8. Understand it

Read the screens involved in `<ref>`. Then walk the journey on the device
with the Maestro MCP (`inspect_screen`, `take_screenshot`): what is tappable,
what loads late, what differs on iOS. Tell the person, in a few lines, how the
feature works and the steps the test will take. Report app bugs you find;
don't fix them.

## 9. Pick the selectors, in this order

1. **Test id**, when the element already has one (`id:` in Maestro).
2. **Text**, when there's no test id but the text is stable (the same on every
   item and every environment).
3. **Position next to another element** (`below:`, `above:`, `childOf:`),
   when a nearby element has a test id or stable text.
4. **None of these is reliable** (test data, repeated elements, icons)
   → **STOP and ask**:
   "This element needs a test id. I'd add this one line to `<file>`: `<line>`.
   Go ahead?"
   - Only on **GO**: add it in the app repo (test id lines only, no other
     change) and prepare a separate app PR (that PR, again, only on a GO). A
     new build is needed before the test can use it.
   - No GO: say which step can't be tested reliably. Last resort, only if the
     person agrees: a point on the screen, only inside a subflow (it can
     break on another screen size). Otherwise continue without that step.

## 10. Write the flow

`tests/mobile/app/flows/<feature>/<name>.yaml`, following
`tests/mobile/README.md`: start with `subflows/start-clean.yaml`, a
`label:` on every step, tags, behaviour not data, undo what the test changed,
platform blocks only where a difference is proven. Copy the shape of an
existing flow in the same area.

## 11. Prove it: 5 × Android, 5 × iOS

Follow `docs/definition-of-done.md`. Before the first run on each platform,
**show the command and ask** whether you run it or the person does. Then run
the flow until it passes **5 times in a row on each platform**. Any failure
resets that platform's count: find the cause first (a wait too short, a wrong
selector, data, an app bug), fix it, start again. Keep the results table.
Never call it done on fewer runs or on one platform.

**If the project runs tests in CI or a device cloud:** after the local 5/5,
ask before starting cloud runs (they can cost money or use a shared quota).
Then run the flow until it passes **5 times in a row there too**, on Android
and iOS, with the same reset rule. If it fails only there, find out what's
different (device, OS version, timing, data) before changing the test.

## 12. Human review

Show the flow file and the table. Apply the changes the person asks for. If
the flow changed, go back to step 11.

## 13. Commit, push, PR — each with a yes

Ask before each of the three, and wait for a clear yes every time: one yes
for the commit, another for the push, another for the PR.

Show `git status` and the diff. Commit only what belongs to this test. If the
test needs app code that isn't on `main` yet (a feature branch, or test ids
from an unmerged PR), the PR is a **draft** that says "waits for app PR
<link>".
