import Foundation
import SwiftData

@Model
final class Capture {
    @Attribute(.unique) private(set) var id: UUID
    private(set) var text: String
    private(set) var createdAt: Date

    init(text: String, createdAt: Date = .now) {
        self.id = UUID()
        self.text = text
        self.createdAt = createdAt
    }
}
