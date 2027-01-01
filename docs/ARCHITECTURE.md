# Architecture

## Tech Stack
Frontend:
- SwiftUI UI (gestures and animations)
- PencilKit	(Handwriting canvas)
- Apple Vision (Handwriting recognition)
- Swift Concurrency (Asynchronous processing)
- EventKit (Apple Reminders and Calendar integration)
- Google Calendar API (Google Calendar integration)
- URLSession (HTTP communication)

Backend:
- Python (Application logic)
- AWS API Gateway (API endpoints)
- AWS Lambda (Serverless backend execution)
- Amazon Bedrock (AI interpretation and categorization)
- Pydantic (Input/output schema validation)
- Amazon Cognito (User authentication)

Database:
- SwiftData (Local persistence)
- Keychain (Authentication credentials)
- FileManager (Original handwriting storage)

Infra:
- GitHub Actions (CI/CD)
- AWS SAM or CDK (Infrastructure provisioning)
- Amazon CloudWatch	(Backend logging and monitoring)
- AWS IAM (Service permissions)
- Docker

## System Architecture Diagram

```mermaid
flowchart TD
    User["User"]

    subgraph Client["iOS Application"]
        Capture["SwiftUI + PencilKit"]
        OCR["Apple Vision"]
        Processing["Swift Concurrency"]
        DB[("SwiftData")]
        Keychain[("Keychain")]
        Integration["Integration Manager"]

        Capture -->|"Swipe up"| Processing
        Processing -->|"Persist capture"| DB
        Processing --> OCR
        Integration -->|"Record results"| DB
        Integration <--> Keychain
    end

    subgraph Backend["AWS — Stateless Backend"]
        Auth["Amazon Cognito"]
        API["API Gateway"]
        Lambda["Lambda — Python + Pydantic"]
        AI["Amazon Bedrock"]

        Auth -.-> API
        API <--> Lambda
        Lambda <--> AI
    end

    subgraph Apps["Productivity Applications"]
        Reminders["Apple Reminders"]
        Calendar["Google Calendar"]
        Notes["Internal Notes"]
    end

    User --> Capture
    OCR -->|"Recognized text via URLSession"| API
    API -->|"Structured JSON"| Integration

    Integration -->|"EventKit"| Reminders
    Integration -->|"Google Calendar API"| Calendar
    Integration --> Notes
    Notes --> DB

    classDef ios fill:#dbeafe,stroke:#3b82f6,color:#172554
    classDef aws fill:#ffedd5,stroke:#f97316,color:#431407
    classDef apps fill:#dcfce7,stroke:#16a34a,color:#052e16

    class Capture,OCR,Processing,DB,Keychain,Integration ios
    class Auth,API,Lambda,AI aws
    class Reminders,Calendar,Notes apps
```

## Local database schema

Jot uses one on-device SwiftData store. The app registers [Capture](../ios/Jot/Jot/Domain/Capture.swift) and [UnfinishedJot](../ios/Jot/Jot/Domain/UnfinishedJot.swift) on its window group so all screens share the same model container. SwiftUI previews use isolated in-memory stores.

```mermaid
erDiagram
    UnfinishedJot {
        String key UK "Single local scratchpad"
        String text "Unsubmitted text"
    }
    Capture {
        UUID id UK "Unique identifier generated for each jot"
        String text "Original text including whitespace and line breaks"
        Date createdAt "Creation time"
    }
```

All fields are required. SwiftData manages internal record identity separately from the unique `id` used by Jot. Two captures can have identical text and timestamps. History queries only captures.

The scratchpad saves its draft after 250 ms without edits and when the app becomes inactive or the scratchpad disappears. Erasing the text removes the recovery copy. Submitting inserts a capture and deletes the recovery copy in one SwiftData save, so a failed transaction leaves the last saved draft available.

## Testing Strategies
Loop: Test Driven Development
- Unit Tests
- Integration Tests
- End-to-End testing
- Performance testing

## Current implementation and decisions

The system architecture diagram describes the target system. The scratchpad launches independently of the backend. SAM's local HTTP API exposes the Python Lambda handler for separate testing. Pydantic validates the request. The handler echoes the text without saving it. See the [API contract](API.md).

- Keep capture history, processing state and original drawings on the device. External apps own their reminders and calendar events. Local-only data needs a backup or sync strategy if cross-device recovery becomes a requirement.
- Keep the backend stateless. Return structured suggestions to iOS so the device can use native permissions and record delivery results. No cloud database is planned for the initial workflow.
- Run CI without cloud credentials. Revisit deployment and endpoint protection in Phase 3 before sending real captures to a hosted API.
