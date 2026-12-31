import SwiftData

extension ScratchpadDraft {
    enum SaveError: Error {
        case emptyDraft
    }

    @MainActor
    mutating func save(in container: ModelContainer) throws {
        try submit { capture in
            // Keep a failed insert out of the shared context's autosave.
            let context = ModelContext(container)
            context.insert(capture)
            try context.save()
        }
    }

    @MainActor
    mutating func submit(persist: (Capture) throws -> Void) throws {
        guard canSubmit else { throw SaveError.emptyDraft }
        try persist(Capture(text: text))
        text = ""
    }
}
