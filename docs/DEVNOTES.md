# Developer notes

## Find the code

Paths are relative to [the app source](../ios/Jot/Jot/).

| Change | Start here |
| --- | --- |
| Store configuration or root navigation | `App/JotApp.swift`, `App/AppRootView.swift` |
| Editor focus, feedback, or autosave timing | `Features/Scratchpad/ScratchpadView.swift` |
| Submission eligibility or storage | `ScratchpadDraft.swift`, `ScratchpadDraft+Persistence.swift` in the scratchpad folder |
| Gesture threshold | `Features/Scratchpad/SubmissionSwipe.swift` |
| Saved models | `Domain/Capture.swift`, `Domain/UnfinishedJot.swift` |
| History rows and selectable text | `Features/History/CaptureHistoryView.swift`, `Features/History/CaptureDetailView.swift` |

## Behavior to preserve

- A swipe starts on the arrow. At release, upward travel must be at least 72 points and exceed 1.5 times horizontal travel. Pulling back cancels the save.
- Keep scrolling separate from submission. Tap and VoiceOver activation use the same save action.
- Trim only the two-line history preview. The read-only detail view uses `UITextView` for partial selection and copying.
- Check the draft and capture separately when debugging recovery. Saving a draft must never create a history entry.

## Quick checks

Run `swift test --package-path ios` from the repository root. Build the app separately in Xcode to check SwiftUI.

1. Type a multiline note, visit History, and return. Background and reopen Jot. Confirm the draft is intact.
2. Save twice in quick succession without entering new text. Expect one history entry and an empty editor.
3. Relaunch, open the saved jot, and copy a passage across a line break. Check the original spacing.

For the optional backend, run `sam local start-api --profile jot-dev` from `backend/` after the [initial build](DEVELOPMENT.md). Use the [API example](API.md) to test it separately.
