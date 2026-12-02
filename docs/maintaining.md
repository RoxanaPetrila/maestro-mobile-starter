# Keeping the test suite healthy

A test suite is only useful if people trust it. A red test must mean "the app
is broken", not "the test is flaky again". These are the habits that keep it
that way.

## Naming

- **One file = one thing a user does**, named for it, in plain words:
  `search-shows-results.yaml`, `sign-in-wrong-password.yaml`.
- **One folder per feature**: `flows/search/`, `flows/auth/`, `flows/cart/`.
- The `name:` inside the file says the same in a sentence:
  `Search shows results, or an empty state when nothing matches`.
- **Every step has a `label:`** in plain words, so a failure reads like "Check
  at least one result is shown", not like a line number.

## Tags

| tag | when to use it |
|---|---|
| `regression` | the test is part of the full run |
| the feature (`search`, `auth`, …) | always, so one area can be run alone |
| `android-only` / `ios-only` | the test can't run on the other platform. Write the reason in the file. |
| `util:flow` | a helper inside `flows/` that isn't a test |

## Android and iOS differences

- Start with **one flow for both platforms**.
- Add a `runFlow: when: platform:` block **only when a difference is proven**:
  you saw it fail on one platform and found why.
- Put the difference in a **subflow** when you can, so the tests stay clean.
- Write the reason in a comment next to it. Someone will want to remove it
  one day.

## Flaky tests

A flaky test passes sometimes and fails sometimes, with no change to the app.
When one shows up:

1. **Run it 5 times on the platform where it failed**, and keep the results
   table ([definition of done](definition-of-done.md)).
2. **Read the failure, not just the red mark:** the screenshot, the step that
   failed, what was on the screen.
3. **Find the cause.** The usual ones:
   - waiting a fixed time instead of waiting **for something**
     (`extendedWaitUntil`);
   - a selector that matches two elements, or text that changes with the
     data;
   - data left behind by an earlier test (a test must undo what it changed);
   - a system popup or keyboard covering the button;
   - a real app bug that only shows up sometimes. Report it!
4. **Fix the cause**, then prove the test again: 5 passes in a row on both
   platforms.

**Never** "fix" flakiness with a longer blind wait or a retry around the whole
test. That hides the problem and makes every run slower.

## When the app changes

- A screen is redesigned → update its flows in the same PR as the redesign if
  you can, or right after.
- A test id is renamed → search for the old id in `tests/` and update every
  flow that uses it.
- The app's start changes (a new welcome screen, a new popup) → only the
  subflows (`start-clean.yaml`, `dismiss-first-run-popup.yaml`) need to
  change. That's why they are subflows.

## Removing a test

Remove a test when the feature is gone, or when another test already checks
the same thing. Say why in the commit message. Don't keep tests that are
always skipped: a test nobody runs is a test nobody trusts.

## Before every PR

```bash
scripts/check.sh
```

It checks every flow's Maestro syntax and every link in the docs.
