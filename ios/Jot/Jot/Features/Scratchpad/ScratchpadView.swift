import SwiftUI

struct ScratchpadView: View {
    @State private var draft = ""
    @FocusState private var isEditorFocused: Bool

    var body: some View {
        TextEditor(text: $draft)
            .focused($isEditorFocused)
            .font(.body)
            .padding(.horizontal, 16)
            .accessibilityLabel("Scratchpad")
            .navigationTitle("Jot")
            .onAppear {
                isEditorFocused = true
            }
    }
}

#Preview("Empty scratchpad") {
    NavigationStack {
        ScratchpadView()
    }
}
