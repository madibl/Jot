# Jot development workflow

## Where changes belong

| Path | Purpose |
| --- | --- |
| `ios/Jot/Jot/App/` | App entry point and top-level composition |
| `ios/Jot/Jot/Features/Scratchpad/` | Scratchpad screen and its feature-specific code |
| `ios/Jot/Jot/Features/History/` | History list, empty state, and read-only detail |
| `ios/Jot/Jot/Domain/` | SwiftData capture and draft models |
| `ios/DomainTests/`, `ios/ScratchpadTests/` | Model, gesture, persistence, and recovery tests |
| `ios/Jot/Jot/Networking/` | API client shared with the Swift test package |
| `ios/Jot/Jot.xcodeproj/` | Shared Xcode project settings |
| `backend/src/` | Lambda handler and deployment dependencies |
| `backend/tests/` | Python tests for the handler |
| `backend/template.yaml` | SAM resources and API routes |
| `docs/` | [Architecture](ARCHITECTURE.md), research, and development guides |

Create a folder under `Features/` for each new user-facing feature. Keep its views and supporting types together. Move code into a shared folder when a second feature needs it.

## SwiftUI state ownership

Give each value one owner. Start with the nearest view that needs it and move ownership up to the closest common ancestor when siblings share it.

| Need | Convention |
| --- | --- |
| Temporary screen state | Use private `@State` for values such as draft text and private `@FocusState` for keyboard focus. |
| Child view inputs | Pass read-only values as `let`. Use `@Binding` when a child edits a parent-owned value. Pass a closure for actions such as submitting a jot. |
| Derived values | Compute values such as `canSubmit` from the current draft and save status. Avoid storing a second copy that can fall out of sync. |
| Shared feature logic | When multiple views need the same behavior, consider an `@MainActor @Observable` model owned by the feature root in `@State`. Children can read the model directly or use `@Bindable` for editable fields. |
| App-wide dependencies | Configure shared resources such as the SwiftData container at the app root. Use the environment for dependencies needed throughout a view hierarchy. |

`ScratchpadView` owns the active draft. The editor receives a binding to the text. The button and swipe gesture call the same submission action, which clears the draft only after a successful save. History reads only submitted captures. A separate SwiftData record restores the unfinished draft across launches.

## SwiftUI previews

- Keep named `#Preview` blocks at the end of the view's file. Name each preview for the state it shows, such as “Empty scratchpad”.
- Preview a feature directly with only the context it needs. Wrap `ScratchpadView` in a `NavigationStack` to display its title. Preview `AppRootView` directly to check the launch screen with the app's own navigation.
- Add previews when states differ visually, such as an empty history and a populated one. Use fixed sample data, local bindings, and in-memory SwiftData containers as needed. Previews should run without SAM, credentials, or access to saved user data.

## Branches and pull requests

Keep `main` runnable. Start each new change from an up-to-date `main` on a short-lived branch. Finish or save current work before switching branches.

```sh
git switch main
git pull --ff-only
git switch -c ios/typed-scratchpad
```

Use a short area and description for new branch names, such as `backend/request-validation` or `ci/backend-checks`. Existing branches can keep their names.


## Local checks

From the repository root, run the backend checks with the existing virtual environment.

```sh
cd backend
.venv/bin/ruff check src tests
.venv/bin/python -m pytest -q
```

These tests call the Python handler directly. They run without Docker or AWS credentials.

For a local backend check, start Docker Desktop and run these commands from `backend/`. Rebuild after changing the handler or its dependencies so SAM uses the latest code.

```sh
export DOCKER_HOST="$(docker context inspect --format '{{.Endpoints.docker.Host}}')"
sam build --use-container --profile jot-dev
sam local start-api --profile jot-dev
```

Use your own local profile name if it differs. In a second terminal, run the [API example](API.md) and verify the response. Stop SAM with Control-C.

To run the app independently, open `ios/Jot/Jot.xcodeproj` in Xcode, select the Jot scheme and an iPhone simulator, and press Command-R. The scratchpad works offline and restores the last saved draft.

Keep credentials outside the repository. Share configuration examples with placeholder values in `.env.example`. Keep local overrides in ignored files such as `.env.local` or `Debug.local.xcconfig`.

## First-time setup

For iOS, install Xcode 27 with an iOS 27.1 or newer SDK and simulator runtime. Select full Xcode in Settings → Locations → Command Line Tools.

For backend development, install Python 3.12, AWS SAM CLI, and Docker Desktop. From the repository root, create the backend environment once.

```sh
cd backend
python3.12 -m venv .venv
.venv/bin/python -m pip install -r requirements-dev.txt
.venv/bin/python -m pip check
.venv/bin/ruff format --check src tests
sam validate --lint --region us-east-1
```

The SAM example above assumes an existing AWS project sign-in. To renew the session, run `aws login --profile jot-dev --region us-east-1`. No AWS account is needed for the unit tests.

Keep Lambda dependencies pinned in `src/requirements.txt`. The development file includes that file and pins the test and lint tools separately. When updating a dependency, resolve its transitive pins in a clean Python 3.12 environment, run the checks above and rebuild in Docker. Use `.venv/bin/ruff format src tests` to apply formatting.

## Swift checks and configuration

From the repository root, run the same checks as CI.

```sh
swift test --package-path ios
swift test --package-path ios -c release
xcodebuild -project ios/Jot/Jot.xcodeproj -scheme Jot \
  -configuration Debug -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO build
```

Swift Testing runs the domain, scratchpad, and networking suites on macOS. Tests use isolated SwiftData stores and simulated HTTP responses. The simulator build separately checks SwiftUI integration. Use four-space indentation and Xcode's Re-Indent command for Swift changes. Keep networking code under `ios/Jot/Jot/Networking/` and its tests under `ios/Tests/`.

The API client is currently separate from the launch screen. In Debug it defaults to the simulator's loopback endpoint. To override it, set `JOT_API_URL` under Product → Scheme → Edit Scheme → Run → Arguments → Environment Variables. Supply the full URL including the route and any stage prefix. Only Debug allows HTTP on localhost or 127.0.0.1. Release requires an explicit HTTPS endpoint and returns no configured client without one. Scheme variables only apply when launching from Xcode. A distributed build will need its own endpoint configuration before TestFlight.

## Scratchpad regression check

Run this check in the iPhone simulator with the software keyboard visible after changing editor layout or gestures.

1. Type `Start`, press Return twice, and paste enough text to fill several screens. Include a paragraph long enough to wrap without manual line breaks.
2. Add `End` on a new line. Verify the insertion point stays above the keyboard and the placeholder stays hidden.
3. Scroll back to the top and change `Start` to `Edited start`. Verify the blank line remains.
4. Scroll back down to `End`. Confirm that scrolling neither clears nor submits the draft.

## Phase 1 release checks

Run both Swift test configurations above. The workflow tests use isolated stores to exercise rapid saves, lengthy drafts, relaunch, and blank submissions. For the interactive checks, use a test simulator with synthetic data. Leave SAM stopped.

| Check | Expected result |
| --- | --- |
| Launch with an empty store and open History | The editor focuses on launch. History shows guidance and no rows. |
| Type a multiline draft, open History, go back, then background and relaunch | The exact draft returns and stays out of History. |
| Tap Submit, then type another note and swipe the arrow up | Both notes appear once, newest first. Each successful save clears the editor. |
| Drag sideways, release early, or cross the threshold and pull back | The draft remains editable and no new row appears. |
| Open a long capture and select part of its text | The complete text and timestamp are readable. Copy preserves selected line breaks. Editing is unavailable. |
| Repeat with dark mode, accessibility text sizes, and a smaller screen | Text wraps without overlapping controls. The active line stays visible above the keyboard. |
| Enable VoiceOver and Reduce Motion | The editor, history button, and submit action have meaningful labels. Double-tap submits once. The arrow stays in place during a drag. |
| Repeat on a physical device in airplane mode | Capture, recovery, history, and detail work offline. Successful submission provides haptic feedback on supported devices. |

## Continuous integration

[CI](../.github/workflows/ci.yml) runs on pull requests to main, pushes to main, and manual dispatch. The Linux job checks dependencies, Ruff, pytest, and SAM. The Xcode job runs the domain, scratchpad, and networking suites in Debug and Release and builds the simulator app. Neither job deploys or requires AWS credentials. Inspect each job in GitHub Actions for the first failing command.

New commits to a pull request cancel superseded CI runs. The iOS job's 20-minute timeout covers execution after a runner starts. GitHub controls how long a job can wait for an Xcode runner.

Once [runner recovery](../.github/workflows/retry-ios.yml) is on the default branch, it can request one retry of the iOS job when GitHub reports a hosted runner acquisition failure before any steps ran. It checks that the original attempt is still current and skips stale pushes, closed or superseded PRs, and PRs whose source cannot be verified. Manual cancellations and test failures do not trigger a retry. Recovery runs on Linux with the built-in token, reads only GitHub metadata, and never checks out repository code. If the retry also fails, inspect the job annotations and GitHub Actions status before manually rerunning the job.
