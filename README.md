# Jot
Low friction app to jot down any notes by hand, and have it distributed to your productivity management apps. You can select what apps go where, and even go into specifics like which reminder lists, which category, etc. 

Jot works as a central hub for all of your thoughts and jots throughout the day. Like a personal assistant, jot will organize and send your notes and reminders to your own productivity management app!

Imaging you are mid-conversation, and you remember a grocery list item. Writing "Buy apples" will automatically send your note to a list. Furthermore, if you organize your notes, reminders, and calendar into separate lists (say you have a separate personal to-do list, and a work to-do list, or a calendar for work, and another for school), this app will send your jot to the right spot! 

# Core Features
Scratchpad
Apple Vision handwriting recognition
AI powered natural language detector and categorization
Native app distribution supporting Apple Reminders, Apple Calendar, Google Calendar.

## Development

See the [development workflow](docs/DEVELOPMENT.md) for repository layout, local checks, and pull requests.

The iOS app opens offline. The local Lambda handler can be tested separately. See the [API contract](docs/API.md) and [architecture decisions](docs/ARCHITECTURE.md).

## Roadmap

1. Build the typed scratchpad, swipe submission, SwiftData storage, and capture history.
2. Add adapters for Reminders, EventKit calendars, and internal notes.
3. Add structured AI interpretation and routing to the direct Lambda handler. Evaluate providers and revisit cloud deployment.
4. Connect the persistent processing queue, offline recovery, activity history, and undo.
5. Add PencilKit capture, stroke storage, and handwriting recognition.
6. Integrate Google Calendar with OAuth and duplicate prevention.
7. Expand the dashboard, sync, personalization, widgets, authentication, and TestFlight distribution.
