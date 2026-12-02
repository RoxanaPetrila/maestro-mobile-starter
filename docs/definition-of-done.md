# Definition of done for a test

A new or changed test is **done** only when all of these are true:

1. **It passes 5 times in a row on Android**, on a local emulator.
2. **It passes 5 times in a row on iOS**, on a local simulator.
3. **If the project runs tests in CI or a device cloud** (for example Maestro
   Cloud): after the local 5/5, it also passes **5 times in a row there**, on
   Android and iOS. Projects without CI or a cloud skip this step.
4. **A human has reviewed it**: the flow file and the results table.
5. **The human said yes** to the PR. Only then is the PR opened.

The same rule applies whether a person or an AI agent wrote the test.

## Why 5 times in a row, on both platforms

One pass proves very little. A flow can pass once by luck: a screen happened
to load fast, or the data happened to fit. Five passes in a row show it is
**stable**. Android and iOS often behave differently (timing, keyboards,
accessibility labels, system popups), so a pass on one says nothing about the
other.

## Why CI or the cloud too, when the project has it

That's where the test will run from now on, for everyone. Cloud and CI devices
differ from your own: other screen sizes, OS versions, slower machines, a fresh
device every time. A test that is stable only on your laptop will fail there
and lose the team's trust.

- **Ask before starting cloud runs.** They can cost money or use up a shared
  quota.
- **Local first, cloud second.** Fix everything locally, then go to the
  cloud. It is faster and cheaper.
- **A cloud failure resets the cloud count**, the same way as locally. If it
  fails only in the cloud, find out what's different there (device, timing,
  data) before you change the test.

## The rules of the count

- **Any failure resets that platform's count to 0** (locally and in the
  cloud, each counted on its own).
- **Find the cause before you run again.** Common causes: a wait that's too
  short, a wrong or fragile selector, test data that changed, or a real app
  bug. Fix the cause, then start counting again.
- **Never "fix" a failure with a longer blind wait.** Wait for something
  visible (`extendedWaitUntil`) instead.
- **A real app bug is not a test failure to hide.** Write it down and tell the
  human. The test stays red, or that step is left out, with a comment saying
  why.
- **If the flow changes after review, the count starts again.**

## The results table

Keep it while proving the test, and show it at review time:

| run | platform | result | passes in a row | time | note |
|---|---|---|---|---|---|
| 1 | Android | pass | 1 | 41 s | |
| 2 | Android | fail | 0 | 28 s | results list loaded late → wait for the list, not a fixed time |
| 3 | Android | pass | 1 | 43 s | count restarted after the fix |
| … | | | | | |
| 7 | Android | pass | 5 | 42 s | Android done |
| 8 | iOS | pass | 1 | 50 s | |
| … | | | | | |
| 12 | iOS | pass | 5 | 52 s | iOS done |
| 13 | Android (cloud) | pass | 1 | 61 s | only if the project has CI / a cloud |
| … | | | | | |

## The PR

- Opened only after the human's yes.
- Contains only what belongs to this test.
- If the test needs app code that isn't on the app's `main` yet (a feature
  branch, or new test ids in an unmerged app PR), the PR is a **draft** that
  says which app PR it waits for.
