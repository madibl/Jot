import Foundation
import Testing
@testable import JotDomain

@Test func capturePreservesOriginalTextAndTimestamp() {
    let original = "  Buy apples 🍎\n\n\tCall Sam  "
    let timestamp = Date(timeIntervalSince1970: 1234)
    let capture = Capture(text: original, createdAt: timestamp)

    #expect(capture.text == original)
    #expect(capture.createdAt == timestamp)
}

@Test func identicalJotsHaveDistinctIdentities() {
    let first = Capture(text: "Buy apples")
    let second = Capture(text: first.text, createdAt: first.createdAt)

    #expect(first.id != second.id)
}
