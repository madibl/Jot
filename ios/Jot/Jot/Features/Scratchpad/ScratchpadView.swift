import SwiftUI

struct ScratchpadView: View {
    @State private var draft = ""
    @FocusState private var isEditorFocused: Bool

    var body: some View {
        TextEditor(text: $draft)
            .focused($isEditorFocused)
            .overlay(alignment: .topLeading) {
                if draft.isEmpty {
                    Text("Jot something down…")
                        .foregroundStyle(.secondary)
                        .padding(.leading, 5)
                        .padding(.top, 8)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
            }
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
