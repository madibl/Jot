# Architecture

## Local capture

`JotApp` shares one SwiftData container across the app. `AppRootView` owns the navigation stack. The scratchpad, history, and detail screens work offline.

```mermaid
flowchart LR
    editor[Scratchpad] -->|Pause or leave| draft[(UnfinishedJot)]
    draft -->|Restore on launch| editor
    editor -->|Tap or swipe| save[Save transaction]
    save -->|Insert| captures[(Capture)]
    save -->|Delete draft| draft
    captures -->|Newest first| history[History]
    history --> detail[Read-only detail]
```

## Local database schema

```mermaid
erDiagram
    UnfinishedJot {
        String key UK "Single local scratchpad"
        String text "Unsubmitted text"
    }
    Capture {
        UUID id UK "Unique identifier for each jot"
        String text "Original text including whitespace and line breaks"
        Date createdAt "Creation time"
    }
```

- [UnfinishedJot](../ios/Jot/Jot/Domain/UnfinishedJot.swift) holds one recovery copy under the key `scratchpad`. Clearing the editor removes it.
- [Capture](../ios/Jot/Jot/Domain/Capture.swift) represents one submission. Identical text can produce distinct captures. All fields are required.
- The models share a store but have no relationship. History queries only captures. Previews use isolated in-memory stores.

## Save and recovery

1. `ScratchpadView` owns the current text. It saves a recovery copy after 250 ms without edits, when the scene becomes inactive, or when the view disappears.
2. Tap and swipe share one submission path. It rejects whitespace-only drafts and preserves the original text of valid ones.
3. A dedicated `ModelContext` inserts the capture and deletes the draft in one save. A failed insert cannot later autosave through the shared context.
4. Success clears the editor and restores focus. Failure keeps the text available for retry. After an abrupt termination, only the last successful draft write is recoverable.

## Backend boundary

The [local API](API.md) validates and echoes text through API Gateway, a Python Lambda handler, and Pydantic. The capture flow never calls it. SAM and Docker support local backend testing.

## Planned integrations

- **Input** — PencilKit will capture strokes. Apple Vision will recognize handwriting. Original drawings will stay on the device.
- **Interpretation** — The iOS client will send text and destination context through URLSession. A stateless Lambda will use Bedrock to return structured suggestions. Revisit Cognito and endpoint protection before deployment.
- **Delivery** — iOS will create items through EventKit, the Google Calendar API, or internal notes. External apps own their records. Jot will keep processing state locally and credentials in Keychain.

No cloud database or cross-device recovery is part of the current design.
