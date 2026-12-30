# Phase 0 - Setup

- Verified the full local round trip from the iOS Simulator through SAM to Lambda and back. Sending “Buy apples” returned HTTP 200, the original text, and an empty list of items.

#### Local development environment

- Set up the SwiftUI project in Xcode 27.3 and selected the full Xcode installation with `xcode-select` so command-line builds work.
- Built, installed, and launched Jot on an iPhone 18 Pro simulator running iOS 27.3.
- Set up Python 3.12 and a virtual environment in `backend/.venv`. Installed Boto3, Pydantic, Pytest, and Ruff.
- Verified the AWS CLI, AWS SAM CLI, and Docker Desktop installation and confirmed the Docker engine was running.
- Fixed SAM’s Docker connection by pointing `DOCKER_HOST` at `unix://$HOME/.docker/run/docker.sock`. Documented how to get the socket from the active Docker context.

#### AWS account and CLI

- Created an AWS Free plan account, enabled MFA, and configured billing alerts.
- Used the existing AWS project identity for browser-based sign-in with `aws login`. This avoided creating a separate IAM user, group, or long-lived access keys.
- Configured the local `jot-dev` profile for `us-east-2` and JSON output. Verified the signed-in identity with `aws sts get-caller-identity`.

#### Backend and local API

- Defined an API Gateway HTTP API, a Python 3.12 ARM64 Lambda function, the `dev` stage, and an API URL output in `backend/template.yaml`.
- Implemented `POST /v1/interpret` with a direct Lambda handler and Pydantic request validation. The placeholder echoes text without storing or categorizing it.
- Passed basic and linted SAM template validation, built the deployment package in Docker, and invoked the function locally.
- Started the local API at `http://127.0.0.1:3000/v1/interpret`. Verified HTTP 200 for valid input and HTTP 400 for a missing text field using curl.
- Added five passing Pytest cases covering valid input, missing body, missing text, incorrect type, and malformed JSON.
- Configured Pytest and Ruff in `backend/pyproject.toml`. Pinned runtime and development dependencies separately and passed dependency, lint, and formatting checks.

#### iOS connectivity

- Replaced the starter screen with a text field, a Send button, progress feedback, response details, and error messages. Blank submissions are disabled.
- Added an asynchronous URLSession client with Codable request and response models. Verified the success and unavailable-server screens in the simulator.
- Added the `JOT_API_URL` override. Debug defaults to local SAM. Release requires an explicit HTTPS endpoint before sending.
- Set up Swift Testing through Swift Package Manager using the app’s networking sources and simulated HTTP responses. All three tests passed in Debug and Release, covering JSON exchange, server errors, and endpoint selection.

#### GitHub, CI, and documentation

- Connected the repository to GitHub and pushed the setup work on `testing_backend`. Documented short-lived branches, commit conventions, and pull requests into `main`.
- Updated `.gitignore` to exclude local credentials, signing profiles, environment overrides, build artifacts, and test output.
- Configured [GitHub Actions](../.github/workflows/ci.yml) for pull requests into `main`, pushes to `main`, and manual runs. The workflow needs no AWS credentials.
- Added Linux checks for Python dependencies, Ruff, Pytest, and SAM validation. Added Xcode checks for Debug and Release networking tests and a simulator build.
- Verified the workflow YAML and ran the underlying checks locally. A GitHub-hosted run was still unverified at the end of local setup.
- Documented the [roadmap](../README.md), [development workflow](DEVELOPMENT.md), [API contract](API.md), [architecture decisions](ARCHITECTURE.md), and [AWS research](RESEARCH/AWS.md).