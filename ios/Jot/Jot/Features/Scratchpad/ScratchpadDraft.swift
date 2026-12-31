struct ScratchpadDraft {
    var text = ""

    var canSubmit: Bool {
        text.contains { !$0.isWhitespace }
    }
}
