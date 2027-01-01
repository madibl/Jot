# Development log

## Phase 1 — Native application foundation

### Capture and storage

- Replaced the API demo with a focused multiline editor. Kept the networking client and tests separate.
- Split app navigation, domain models, and feature views. Added SwiftUI previews with isolated data.
- Added tap and swipe submission, direction checks, cancellation, and visual, haptic, and VoiceOver feedback.
- Added local SwiftData captures and a separate recovery record. Submission saves the jot and removes its draft together.
- Added newest-first History, an empty state, timestamped previews, and read-only details with selectable text.

### Testing and CI

- Covered draft validation, persistence, duplicate prevention, swipe thresholds, relaunch, and upgrades from the capture-only store.
- Added a targeted CI retry for unassigned GitHub-hosted iOS runners and cancellation of superseded PR runs.
- Verified the local capture and recovery flow in the simulator. Physical-device haptics, airplane mode, VoiceOver, and Reduce Motion still need manual checks.

### Work tested on separate branches

- `p1/handle_failures` added retry controls for startup, history, and failed writes, plus simulated storage failures.
- `p1/validate` added Dynamic Type adjustments and workflow tests for 25 consecutive saves and a 500-line draft.

## Phase 0 — Setup

- Verified the full local round trip from the iOS Simulator through SAM to Lambda and back.

### Local development environment

- Set up the SwiftUI project in Xcode 27.3
- Set up Python 3.12 and a virtual environment in `backend/.venv`. Installed Boto3, Pydantic, Pytest, and Ruff.
- Verified the AWS CLI, AWS SAM CLI, and Docker Desktop installation and confirmed the Docker engine was running.
- Fixed SAM’s Docker connection by pointing `DOCKER_HOST` at `unix://$HOME/.docker/run/docker.sock`. Documented how to get the socket from the active Docker context.

### AWS account and CLI

- Created an AWS Free plan account, enabled MFA, and configured billing alerts.
- Used the existing AWS project identity for browser-based sign-in with `aws login`. This avoided creating a separate IAM user, group, or long-lived access keys.
- Configured the local `jot-dev` profile for `us-east-2` and JSON output. Verified the signed-in identity with `aws sts get-caller-identity`.

### Backend and local API

- Defined an API Gateway HTTP API, a Python 3.12 ARM64 Lambda function, the `dev` stage, and an API URL output in `backend/template.yaml`.
- Implemented `POST /v1/interpret` with a direct Lambda handler and Pydantic request validation.
- Passed basic and linted SAM template validation, built the deployment package in Docker, and invoked the function locally.
- Started the local API at `http://127.0.0.1:3000/v1/interpret`. Verified HTTP 200 for valid input and HTTP 400 for a missing text field using curl.
- Added five passing Pytest cases
- Configured Pytest and Ruff in `backend/pyproject.toml`. Pinned runtime and development dependencies separately and passed dependency, lint, and formatting checks.

### iOS connectivity

- Replaced the starter screen with a text field, a Send button, progress feedback, response details, and error messages. Blank submissions are disabled.
- Added an asynchronous URLSession client with Codable request and response models. Verified the success and unavailable-server screens in the simulator.
- Added the `JOT_API_URL` override. Debug defaults to local SAM. Release requires an explicit HTTPS endpoint before sending.
- Set up Swift Testing through Swift Package Manager using the app’s networking sources and simulated HTTP responses.

### GitHub, CI, and documentation

- Updated `.gitignore` to exclude local credentials, signing profiles, environment overrides, build artifacts, and test output.
- Configured [GitHub Actions](../.github/workflows/ci.yml) for pull requests into `main`, pushes to `main`, and manual runs. The workflow needs no AWS credentials.
- Added Linux checks for Python dependencies, Ruff, Pytest, and SAM validation. Added Xcode checks for Debug and Release networking tests and a simulator build.
- Verified the workflow YAML and ran the underlying checks locally. A GitHub-hosted run was still unverified at the end of local setup.
- Documented the [roadmap](../README.md), [development workflow](DEVELOPMENT.md), [API contract](API.md), [architecture decisions](ARCHITECTURE.md), and [AWS research](RESEARCH/AWS.md).
