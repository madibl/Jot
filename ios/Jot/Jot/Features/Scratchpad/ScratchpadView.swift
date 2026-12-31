import SwiftData
import SwiftUI

struct ScratchpadView: View {
    @State private var draft = ScratchpadDraft()
    @FocusState private var isEditorFocused: Bool

    var body: some View {
        TextEditor(text: $draft.text)
            .focused($isEditorFocused)
            .overlay(alignment: .topLeading) {
                if draft.text.isEmpty {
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
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        isEditorFocused = false
                    }
                    .accessibilityHint("Dismisses the keyboard without submitting your jot")
                }
            }
            .onAppear {
                isEditorFocused = true
            }
    }
}

#Preview("Empty scratchpad") {
    NavigationStack {
        ScratchpadView()
    }
    .modelContainer(for: Capture.self, inMemory: true)
}
