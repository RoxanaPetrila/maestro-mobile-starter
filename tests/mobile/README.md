# Mobile UI tests (Maestro)

UI tests for one mobile app on **Android and iOS**, written with
[Maestro](https://maestro.dev) (the flows pass the syntax check of Maestro 2.12.1; newer versions should
work too).

> The example flows in this kit have **not run against a real app yet**. Every
> id and app-specific value is marked `# replace:`. Find them all with
> `grep -rn "replace:" .` from the repo root.

The tests don't choose a server. They test **whatever build is installed** on
the emulator or simulator, so that build must be a **test build**, made for the
test environment ([how](../../docs/mobile-builds.md)). **Never run them on a production build:**
tests create and change data.

- **Build and install a test build:** [docs/mobile-builds.md](../../docs/mobile-builds.md)
- **Write a new test with an AI agent:** run `/writing-maestro-tests` in Claude
  Code from the repo root ([the skill](../../.claude/skills/writing-maestro-tests/SKILL.md)).
- **When is a test done?** [docs/definition-of-done.md](../../docs/definition-of-done.md)

## Before you run

1. **Maestro** is installed (`maestro --version`). For Android you also need
   the JDK your app's Gradle build needs, and the Android SDK. For iOS you need Xcode.
2. **A test build of the app** is installed on the emulator or simulator
   ([how to build it](../../docs/mobile-builds.md)).
3. **One device per platform is switched on:** one Android emulator and one iOS
   simulator. If you have more, add `--device <id>`.
4. **Android: animations are off** (Settings → Accessibility → Remove
   animations). Animations make screens settle late, and flows fail for no real
   reason.
5. **`.env` exists:** `cp tests/mobile/app/.env.example tests/mobile/app/.env`,
   then fill it in and load it (see below).

## How to run

Run from the repo root. First load the `.env` values into the terminal
(Maestro doesn't read `.env` by itself, see below):

```bash
set -a; . tests/mobile/app/.env; set +a
```

Then choose the platform with `--platform`, and the tests by tag:

```bash
maestro test --platform android --include-tags regression --exclude-tags ios-only,util:flow tests/mobile/app
```

```bash
maestro test --platform ios --include-tags regression --exclude-tags android-only,util:flow tests/mobile/app
```

Always exclude the **other** platform's tests and the helpers (`util:flow`).

To run one test:

```bash
maestro test --platform android tests/mobile/app/flows/search/search-shows-results.yaml
```

Every test starts the app clean (it clears the app's data), so each test can
run on its own, in any order.

### The .env file

Values the tests need but that must never be committed (for example a test
account) go in `tests/mobile/app/.env`. Git ignores that file.

Maestro does **not** read this file itself. It uses the `MAESTRO_*` values
that are already loaded in the terminal, which is why every run starts with
`set -a; . tests/mobile/app/.env; set +a`. (Or pass one value directly:
`maestro test -e MAESTRO_TEST_EMAIL=... <flow>`.) A flow uses them like this:
`${MAESTRO_TEST_EMAIL}`.

## Folder layout

```
tests/mobile/app/
  config.yaml          tells Maestro the tests are in flows/ and its subfolders
  .env.example         the values the tests need, without real values
  flows/<feature>/     the tests: one file = one thing a user does
    common/            helpers used only by that feature's tests
  subflows/            helpers used by all tests (clean start, popups)
```

`app/` is one app. A second app (for example an admin or seller app) gets its
own folder next to it.

## Tags

| tag                          | meaning                                                                       |
| ---------------------------- | ----------------------------------------------------------------------------- |
| `regression`                 | part of the full run                                                          |
| `search`, `auth`, …          | the feature, to run one area: `--include-tags search`                         |
| `android-only`               | can't run on iOS yet (the reason is written in the file)                      |
| `ios-only`                   | can't run on Android (the reason is written in the file)                      |
| `util:flow`                  | a helper inside `flows/` (for example `flows/<feature>/common/`), not a test  |

Helpers in `subflows/` don't need `util:flow`: Maestro only looks for tests in
`flows/`.

## Writing tests: the rules

- **Selectors, in this order:**
  1. **test id**: Android `resource-id`, iOS `accessibilityIdentifier`,
     `testID` in React Native; `id:` in Maestro
  2. **visible text**, but only text that never changes
  3. **position relative to another element** (`below:`, `above:`)
  4. **a point on the screen**, as a last resort and only inside a subflow
- **Check behaviour, not data.** Names, prices and counts differ between
  environments and days. Use patterns like `'.+'` ("some text") or
  `'\d+[.,]\d{2}'` ("a price").
- **Leave things as you found them.** A test that changes data (favorites, cart,
  orders, users…) undoes its changes at the end, or a cleanup step removes what
  it created.
- **Android and iOS differences** go in a `runFlow: when: platform:` block, and
  only where the difference is proven. Don't add them "just in case".
- **Give every step a `label:`** in plain words, so the run output reads like a
  checklist.
- **One test, one user journey.** Keep each test short and independent.

More on keeping the suite healthy (naming, flaky tests, removing tests):
[docs/maintaining.md](../../docs/maintaining.md).

## If a run fails

- **The iOS run won't start** (a long error that mentions `XCTestDriverClient`):
  add `--reinstall-driver` to the command.
- **Every test fails at the first step on Android** and the emulator screen is
  black: the emulator fell asleep. Wake it up and run again.
- **A flow fails only sometimes:** see "Flaky tests" in
  [docs/maintaining.md](../../docs/maintaining.md). Don't just add a longer wait.
