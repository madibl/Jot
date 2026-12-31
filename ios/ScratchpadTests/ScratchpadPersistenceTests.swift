import SwiftData
import Testing
@testable import JotCore

@MainActor
@Test func savingDraftPersistsOneUnmodifiedCapture() throws {
    let container = try ModelContainer(
        for: Capture.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    let draft = ScratchpadDraft(text: "  Buy apples\nCall Sam  ")
    try draft.save(in: container)

    let captures = try ModelContext(container).fetch(FetchDescriptor<Capture>())
    #expect(captures.map(\.text) == [draft.text])
}

@MainActor
@Test func blankDraftDoesNotCreateCapture() throws {
    let container = try ModelContainer(
        for: Capture.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    let draft = ScratchpadDraft(text: " \n\t")
    #expect(throws: ScratchpadDraft.SaveError.emptyDraft) {
        try draft.save(in: container)
    }
    let count = try ModelContext(container).fetchCount(FetchDescriptor<Capture>())
    #expect(count == 0)
}
