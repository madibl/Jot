import SwiftData

// One local scratchpad, independent of the submitted captures in History.
@Model
final class UnfinishedJot {
    @Attribute(.unique) private(set) var key: String
    var text: String

    init(text: String) {
        self.key = "scratchpad"
        self.text = text
    }

    static func current(in context: ModelContext) throws -> UnfinishedJot? {
        var request = FetchDescriptor<UnfinishedJot>()
        request.fetchLimit = 1
        return try context.fetch(request).first
    }
}
