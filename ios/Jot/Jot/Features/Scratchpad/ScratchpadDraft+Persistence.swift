import SwiftData

extension ScratchpadDraft {
    enum SaveError: Error {
        case emptyDraft
    }

    @MainActor
    static func restored(from container: ModelContainer) throws -> Self {
        let context = ModelContext(container)
        return try Self(text: UnfinishedJot.current(in: context)?.text ?? "")
    }

    @MainActor
    func saveDraft(
        in container: ModelContainer,
        commit: (ModelContext) throws -> Void = { try $0.save() }
    ) throws {
        let context = ModelContext(container)
        let existing = try UnfinishedJot.current(in: context)
        if text.isEmpty {
            if let existing { context.delete(existing) }
        } else if let existing {
            existing.text = text
        } else {
            context.insert(UnfinishedJot(text: text))
        }
        if context.hasChanges { try commit(context) }
    }

    @MainActor
    mutating func save(
        in container: ModelContainer,
        commit: (ModelContext) throws -> Void = { try $0.save() }
    ) throws {
        try submit { capture in
            // Keep a failed insert out of the shared context's autosave.
            let context = ModelContext(container)
            context.insert(capture)
            // Commit both changes together so a saved jot cannot return as a draft.
            if let unfinished = try UnfinishedJot.current(in: context) {
                context.delete(unfinished)
            }
            try commit(context)
        }
    }

    @MainActor
    mutating func submit(persist: (Capture) throws -> Void) throws {
        guard canSubmit else { throw SaveError.emptyDraft }
        try persist(Capture(text: text))
        text = ""
    }
}
