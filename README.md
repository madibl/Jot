# Jot

Jot is an offline iOS scratchpad. Type a thought, save it, and start the next one. Saved jots and one unfinished draft stay on the device.

## Try it

1. Open `ios/Jot/Jot.xcodeproj` in Xcode 27. Select the **Jot** scheme and an iOS 27.1 or newer simulator. Press **⌘R**.
2. Type a note. Tap the centered arrow or drag it upward until the checkmark appears, then release. **Done** only dismisses the keyboard.
3. Tap the history icon to browse saved jots, newest first. Open a jot to read or copy its original text.

The scratchpad restores unfinished text on launch. No AWS account, Docker, or network connection is required to use the app.

## Development

- [Developer notes](docs/DEVNOTES.md) · Code map, save behavior, and quick checks
- [Development workflow](docs/DEVELOPMENT.md) · Setup, tests, and CI
- [Architecture](docs/ARCHITECTURE.md) · Data flow, local schema, and planned integrations
- [Development log](docs/DEVLOG.md) · Changes by phase
- [API contract](docs/API.md) · Standalone Lambda sample

## Roadmap

| Phase | Scope |
| --- | --- |
| 1 | Typed capture, local storage, history, and draft recovery |
| 2 | Apple Reminders, Apple Calendar, and internal notes |
| 3 | AI interpretation and destination selection through Lambda |
| 4 | Processing queue, automatic routing, retries, and undo |
| 5 | PencilKit handwriting and recognition |
| 6 | Google Calendar integration |
| 7 | Dashboard, sync, personalization, widgets, authentication, and TestFlight |

The long-term goal is to route a jot such as “Buy apples” to the right grocery list. Today, saving it creates a local history entry.
