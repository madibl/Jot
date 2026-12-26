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

## Testing Strategies
Loop: Test Driven Development
- Unit Tests
- Integration Tests
- End-to-End testing
- Performance testing