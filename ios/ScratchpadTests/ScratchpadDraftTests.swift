import Testing
@testable import Scratchpad

@Test(arguments: ["", "   ", "\t", "\n\r\n", " \t\n ", "\u{00A0}\u{2003}"])
func rejectsBlankDrafts(_ text: String) {
    #expect(!ScratchpadDraft(text: text).canSubmit)
}

@Test(arguments: ["Buy apples", "  First\nSecond  ", "\n🍎\t"])
func acceptsContentWithoutChangingIt(_ text: String) {
    let draft = ScratchpadDraft(text: text)
    #expect(draft.canSubmit)
    #expect(draft.text == text)
}

@Test func eligibilityTracksEdits() {
    var draft = ScratchpadDraft()
    #expect(!draft.canSubmit)
    draft.text = "Hello"
    #expect(draft.canSubmit)
    draft.text = " \n"
    #expect(!draft.canSubmit)
}
