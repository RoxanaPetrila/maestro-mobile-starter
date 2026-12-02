# Making a test build for Maestro

How to build the app for the **test environment** and install it on an
Android emulator or an iOS simulator, so the flows in `tests/mobile/` can run
against it.

This is a general checklist. It works for native, React Native, Flutter or
any other mobile app: replace the examples with your app's real commands, and
keep the **order** and the **checks**. They are what make the build safe and
repeatable.

In the commands below, `../your-app` is the app repo: use the path set in
[CLAUDE.md](../CLAUDE.md). <!-- replace: ../your-app -->

> **Never production.** Not the store build, and not any build that talks to
> production servers. Tests create and change data.

The app's own build guide (in the app repo) is the source of truth for
building. This page only adds what testing needs: a build that runs on its own
and talks to the test environment.

**Why a release-style build, not a debug build:** some debug builds need a
development server running on your computer (for example the React Native
bundler or Flutter's hot reload). A release-style build carries everything it
needs, so it runs on its own, like the real app, and the timing is closer to
what users get.

---

## 0. Already have a test build file? Skip the building

If the team or CI gives you a ready test build, you don't need steps 1–6.
Only install it and check it:

1. **Make sure it's the right kind of file:**
   - Android: an `.apk` made for the test environment.
   - iOS simulator: a **simulator** build (an `.app` folder, often shared
     zipped). An `.ipa` is made for real iPhones and **won't install on a
     simulator**: ask the team for a simulator build.
2. **Uninstall the old app first**, then install the new one:
   - Android: `adb uninstall <app id>`, then `adb install <path to the .apk>`
   - iOS: `xcrun simctl uninstall booted <app id>`, then
     `xcrun simctl install booted <path to the .app>`
3. **Check it** (step 7), with one difference for "is it recent?": the
   install date only tells you when you installed it, not which code is
   inside. Compare the build's **version or build number** (in the app's
   settings or about screen, or in the CI run that made it) with the one you
   expect to test.

## 1. One-time setup

| what | how to check |
|---|---|
| Maestro | `maestro --version` |
| Android: the JDK your app's Gradle needs, the Android SDK, an emulator | `java -version`, `adb devices` |
| iOS: Xcode and an iPhone simulator | `xcrun simctl list devices booted` |
| The app's own build tools | see the app's build guide |

Some release builds refuse to start without keys or local config files
(analytics, crash reporting, signing). For a test build, **dummy values or a
local debug signing key** are usually enough. Keep those files git-ignored and
**never commit them**.

## 2. Which code you build

The build contains exactly the code that is checked out. Decide first:

- **The latest `main`**: your copy of the app repo is on `main` (or has
  `origin/main` merged in) with **no uncommitted changes** (`git status` is
  empty).
- **A branch that isn't merged yet**, or your copy has work in progress:
  build in a **separate folder**, so your own copy is never touched:
  ```bash
  git -C ../your-app fetch
  git -C ../your-app worktree add ../your-app-build origin/<branch>
  ```
  Copy the git-ignored local files (step 1) into it. Remove the folder
  afterwards: `git -C ../your-app worktree remove ../your-app-build`.

## 3. Pick the test build

**The normal way: a test build type.** Most apps have one: an Android build
variant (flavour) and an iOS scheme or configuration that point to the test
environment. Use it. If your app doesn't have one yet, ask the developers for
it: it's the cleanest setup for everyone, and it never risks a store build.

**Only if there's no test build type: a temporary edit.** Change the setting
that picks the environment (for example a config file or a build variable),
build, and **undo the edit afterwards** (step 6). Before editing, check the
line you will change still looks the way you expect:

```bash
grep -n "<the line you will edit>" <the file>
```

If it's missing or different: **stop.** The app changed and this page needs
an update first. Never commit the temporary edit: a store build would then
talk to the test environment.

## 4. Android

1. Install dependencies the way the app's guide says.
2. Build the test variant and **save the log to a file**. Read the end of the
   log: it must say **BUILD SUCCESSFUL**. Don't trust the exit code alone.
3. **Uninstall the old app first** (`adb uninstall <app id>`). An old install
   can keep old data and settings.
4. Install the new one (`adb install <path to the .apk>`).

## 5. iOS simulator

1. Install dependencies the way the app's guide says (for example
   `pod install`, if your app uses CocoaPods).
2. Build the test scheme for the simulator, without code signing, and **save
   the log to a file**:
   ```bash
   xcodebuild -scheme <TestScheme> -configuration <TestConfig> -sdk iphonesimulator -destination 'platform=iOS Simulator,name=<your simulator>' -derivedDataPath build/e2e CODE_SIGNING_ALLOWED=NO build > build-ios.log 2>&1; tail -20 build-ios.log
   ```
   (Add `-workspace <App>.xcworkspace` or `-project <App>.xcodeproj`,
   whichever your app has.) The end must say **BUILD SUCCEEDED**.
3. Uninstall the old app, then install the new one:
   ```bash
   xcrun simctl uninstall booted <app id>; xcrun simctl install booted <path to the .app>
   ```

**Known problem:** the first Maestro run on a new iOS build may time out
starting its driver. Run again, and add `--reinstall-driver` if it keeps
failing.

## 6. After the build: put everything back (ALWAYS, even when it failed)

Only if you made a temporary edit (step 3), or the build tools rewrote files:

```bash
git -C ../your-app restore <every file you edited or the tools changed>
```
```bash
git -C ../your-app status
```

`git status` must show only your own changes from before the build. (If you
built in a separate folder, remove that folder instead.)

## 7. Check the installed app

Check, don't trust:

1. **It talks to the test environment.** Look for something that proves it on
   screen (test data, a version or environment label, a debug screen), not
   only in the logs.
2. **The test ids are there.** With Maestro (`inspect_screen`), open a screen
   the tests use and check its ids are found.
3. **It is recent.** The install time must be after the last app-code change
   you want to test:
   - Android: `adb shell dumpsys package <app id> | grep lastUpdateTime`
   - iOS: `stat -f '%Sm' "$(xcrun simctl get_app_container booted <app id>)"`
   - compare with `git -C ../your-app log -1 --format='%ci' <ref>`
