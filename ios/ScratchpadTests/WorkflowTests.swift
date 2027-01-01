import Foundation
import SwiftData
import Testing
@testable import JotCore

@MainActor
struct WorkflowTests {
    @Test func rapidCapturesAndUnfinishedDraftSurviveReopening() throws {
        let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appending(path: "WorkflowTests.store")
        func openStore() throws -> ModelContainer {
            let config = ModelConfiguration(url: url, cloudKitDatabase: .none)
            return try ModelContainer(for: Capture.self, UnfinishedJot.self, configurations: config)
        }

        let submitted = (1...25).map { "Jot \($0)" }
        let unfinished = "  Next idea 🍎\n\n" + String(repeating: "Line with indentation\n  ", count: 500)
        try autoreleasepool {
            let store = try openStore()
            var draft = ScratchpadDraft()
            for text in submitted {
                draft.text = text
                try draft.save(in: store)
                #expect(!draft.canSubmit)
            }
            draft.text = unfinished
            try draft.saveDraft(in: store)
        }

        let reopened = try openStore()
        let context = ModelContext(reopened)
        let captures = try context.fetch(FetchDescriptor<Capture>())
        #expect(captures.count == submitted.count)
        #expect(Set(captures.map(\.id)).count == submitted.count)
        #expect(Set(captures.map(\.text)) == Set(submitted))
        var restored = try ScratchpadDraft.restored(from: reopened)
        #expect(restored.text == unfinished)
        try restored.save(in: reopened)
        let saved = try ModelContext(reopened).fetch(FetchDescriptor<Capture>())
        #expect(saved.filter { $0.text == unfinished }.count == 1)
        #expect(try ScratchpadDraft.restored(from: reopened).text.isEmpty)
    }

    @Test func invalidSubmissionLeavesRecoveryCopyAndHistoryIntact() throws {
        let store = try ModelContainer(
            for: Capture.self, UnfinishedJot.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        )
        var draft = ScratchpadDraft(text: "Saved")
        try draft.save(in: store)
        draft.text = "\n\t  "
        try draft.saveDraft(in: store)
        #expect(throws: ScratchpadDraft.SaveError.emptyDraft) {
            try draft.save(in: store)
        }
        #expect(try ScratchpadDraft.restored(from: store).text == draft.text)
        let captures = try ModelContext(store).fetch(FetchDescriptor<Capture>())
        #expect(captures.map(\.text) == ["Saved"])
    }
}
