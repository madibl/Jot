import SwiftData

extension ScratchpadDraft {
    enum SaveError: Error {
        case emptyDraft
    }

    @MainActor
    func save(in container: ModelContainer) throws {
        guard canSubmit else { throw SaveError.emptyDraft }

        // Isolate this insert so a failed save cannot be autosaved on a later retry.
        let context = ModelContext(container)
        context.insert(Capture(text: text))
        try context.save()
    }
}
