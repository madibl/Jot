import SwiftData
import Testing
@testable import JotCore

@MainActor
@Test func savingDraftPersistsOneUnmodifiedCapture() throws {
    let container = try ModelContainer(
        for: Capture.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    let original = "  Buy apples\nCall Sam  "
    var draft = ScratchpadDraft(text: original)
    try draft.save(in: container)
    #expect(draft.text.isEmpty)
    #expect(!draft.canSubmit)
    #expect(throws: ScratchpadDraft.SaveError.emptyDraft) {
        try draft.save(in: container)
    }

    let captures = try ModelContext(container).fetch(FetchDescriptor<Capture>())
    #expect(captures.map(\.text) == [original])
}

@MainActor
@Test func failedSavePreservesDraftForRetry() throws {
    enum Failure: Error { case unavailable }
    let original = "  Buy apples\nCall Sam  "
    var draft = ScratchpadDraft(text: original)
    #expect(throws: Failure.unavailable) {
        try draft.submit { _ in throw Failure.unavailable }
    }
    #expect(draft.text == original)
    #expect(draft.canSubmit)
    try draft.submit { capture in
        #expect(capture.text == original)
    }
    #expect(draft.text.isEmpty)
}

@MainActor
@Test func blankDraftDoesNotCreateCapture() throws {
    let container = try ModelContainer(
        for: Capture.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    var draft = ScratchpadDraft(text: " \n\t")
    #expect(throws: ScratchpadDraft.SaveError.emptyDraft) {
        try draft.save(in: container)
    }
    let count = try ModelContext(container).fetchCount(FetchDescriptor<Capture>())
    #expect(count == 0)
}
