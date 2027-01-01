import Foundation
import SwiftData
import Testing
@testable import JotCore

@MainActor
private func makeContainer(at url: URL? = nil) throws -> ModelContainer {
    let configuration = url.map { ModelConfiguration(url: $0, cloudKitDatabase: .none) }
        ?? ModelConfiguration(isStoredInMemoryOnly: true, cloudKitDatabase: .none)
    return try ModelContainer(for: Capture.self, UnfinishedJot.self, configurations: configuration)
}

@MainActor
@Test func savingDraftPersistsOneUnmodifiedCapture() throws {
    let container = try makeContainer()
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
    let container = try makeContainer()
    let original = "  Buy apples\nCall Sam  "
    var draft = ScratchpadDraft(text: original)
    #expect(throws: Failure.unavailable) {
        try draft.submit { _ in throw Failure.unavailable }
    }
    #expect(draft.text == original)
    #expect(draft.canSubmit)
    try draft.save(in: container)
    #expect(draft.text.isEmpty)
    let captures = try ModelContext(container).fetch(FetchDescriptor<Capture>())
    #expect(captures.map(\.text) == [original])
}

@MainActor
@Test(arguments: ["", " \n\t", "\u{00A0}\u{2003}"])
func blankDraftDoesNotCreateCapture(_ text: String) throws {
    let container = try makeContainer()
    var draft = ScratchpadDraft(text: text)
    #expect(throws: ScratchpadDraft.SaveError.emptyDraft) {
        try draft.save(in: container)
    }
    let count = try ModelContext(container).fetchCount(FetchDescriptor<Capture>())
    #expect(count == 0)
    #expect(draft.text == text)
}

@MainActor
@Test func consecutiveSubmissionsKeepSeparateCapturesEvenWhenTextRepeats() throws {
    let container = try makeContainer()
    let notes = ["Buy apples", "Call Sam", "Buy apples"]
    var draft = ScratchpadDraft()
    for note in notes {
        draft.text = note
        try draft.save(in: container)
        #expect(draft.text.isEmpty)
    }

    let captures = try ModelContext(container).fetch(FetchDescriptor<Capture>())
    #expect(captures.map(\.text).sorted() == notes.sorted())
    #expect(Set(captures.map(\.id)).count == notes.count)
}

@MainActor
@Test func captureSurvivesReopeningStore() throws {
    let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: directory) }
    let url = directory.appending(path: "Jot.store")
    let original = "  Buy apples 🍎\n\nCall Sam  "

    // Only value types cross the boundary between the two containers.
    let (id, timestamp) = try autoreleasepool {
        let container = try makeContainer(at: url)
        var draft = ScratchpadDraft(text: original)
        try draft.save(in: container)
        let captures = try ModelContext(container).fetch(FetchDescriptor<Capture>())
        let saved = try #require(captures.first)
        return (saved.id, saved.createdAt)
    }

    let reopened = try makeContainer(at: url)
    let captures = try ModelContext(reopened).fetch(FetchDescriptor<Capture>())
    #expect(captures.count == 1)
    let restored = try #require(captures.first)
    #expect(restored.id == id)
    #expect(restored.createdAt == timestamp)
    #expect(restored.text == original)
}

@MainActor
@Test func latestDraftSurvivesRelaunchAndSubmissionRemovesIt() throws {
    let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: directory) }
    let url = directory.appending(path: "Jot.store")
    let original = "  Buy apples 🍎\n\nCall Sam  "

    try autoreleasepool {
        let container = try makeContainer(at: url)
        var draft = try ScratchpadDraft.restored(from: container)
        #expect(draft.text.isEmpty)
        draft.text = "First idea"
        try draft.saveDraft(in: container)
        draft.text = original
        try draft.saveDraft(in: container)
        let context = ModelContext(container)
        #expect(try context.fetchCount(FetchDescriptor<UnfinishedJot>()) == 1)
        #expect(try context.fetchCount(FetchDescriptor<Capture>()) == 0)
    }

    try autoreleasepool {
        let container = try makeContainer(at: url)
        var draft = try ScratchpadDraft.restored(from: container)
        #expect(draft.text == original)
        try draft.save(in: container)
    }

    let reopened = try makeContainer(at: url)
    #expect(try ScratchpadDraft.restored(from: reopened).text.isEmpty)
    let captures = try ModelContext(reopened).fetch(FetchDescriptor<Capture>())
    #expect(captures.map(\.text) == [original])
}

@MainActor
@Test func erasingDraftRemovesRecoveryCopyWithoutChangingHistory() throws {
    let container = try makeContainer()
    var draft = ScratchpadDraft(text: "Already saved")
    try draft.save(in: container)
    draft.text = " \n\t"
    try draft.saveDraft(in: container)
    #expect(try ScratchpadDraft.restored(from: container).text == draft.text)
    draft.text = ""
    try draft.saveDraft(in: container)
    let context = ModelContext(container)
    #expect(try context.fetchCount(FetchDescriptor<UnfinishedJot>()) == 0)
    #expect(try context.fetchCount(FetchDescriptor<Capture>()) == 1)
}

@MainActor
@Test func existingCaptureStoreAcceptsDraftSchema() throws {
    let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: directory) }
    let url = directory.appending(path: "Jot.store")
    try autoreleasepool {
        let config = ModelConfiguration(url: url, cloudKitDatabase: .none)
        let legacy = try ModelContainer(for: Capture.self, configurations: config)
        let context = ModelContext(legacy)
        context.insert(Capture(text: "Existing jot"))
        try context.save()
    }
    let upgraded = try makeContainer(at: url)
    try ScratchpadDraft(text: "New draft").saveDraft(in: upgraded)
    #expect(try ScratchpadDraft.restored(from: upgraded).text == "New draft")
    let captures = try ModelContext(upgraded).fetch(FetchDescriptor<Capture>())
    #expect(captures.map(\.text) == ["Existing jot"])
}

private enum SimulatedWriteError: Error {
    case diskFull
}

@MainActor
@Test func repeatedCommitFailuresKeepRecoveryCopyAndRetrySavesExactlyOnce() throws {
    let container = try makeContainer()
    let text = "  Keep this draft\n🍎  "
    var draft = ScratchpadDraft(text: text)
    try draft.saveDraft(in: container)

    for _ in 0..<2 {
        #expect(throws: SimulatedWriteError.diskFull) {
            try draft.save(in: container) { context in
                #expect(context.hasChanges)
                throw SimulatedWriteError.diskFull
            }
        }
        #expect(draft.text == text)
        #expect(try ScratchpadDraft.restored(from: container).text == text)
        #expect(try ModelContext(container).fetchCount(FetchDescriptor<Capture>()) == 0)
    }

    try draft.save(in: container)
    #expect(throws: ScratchpadDraft.SaveError.emptyDraft) {
        try draft.save(in: container)
    }
    let context = ModelContext(container)
    #expect(try context.fetchCount(FetchDescriptor<UnfinishedJot>()) == 0)
    #expect(try context.fetch(FetchDescriptor<Capture>()).map(\.text) == [text])
}

@MainActor
@Test(arguments: ["Updated text", ""])
func failedDraftUpdateOrDeletionKeepsLastSavedVersion(_ edit: String) throws {
    let container = try makeContainer()
    var draft = ScratchpadDraft(text: "Previous version")
    try draft.saveDraft(in: container)
    draft.text = edit

    #expect(throws: SimulatedWriteError.diskFull) {
        try draft.saveDraft(in: container) { _ in throw SimulatedWriteError.diskFull }
    }
    #expect(draft.text == edit)
    #expect(try ScratchpadDraft.restored(from: container).text == "Previous version")

    try draft.saveDraft(in: container)
    #expect(try ScratchpadDraft.restored(from: container).text == edit)
}
