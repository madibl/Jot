import SwiftData
import SwiftUI

struct ScratchpadView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var draft = ScratchpadDraft()
    @State private var showingSaveError = false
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
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save", action: submit)
                        .accessibilityLabel("Save jot")
                        .accessibilityHint("Saves this draft on your device")
                        .disabled(!draft.canSubmit)
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        isEditorFocused = false
                    }
                    .accessibilityHint("Dismisses the keyboard without submitting your jot")
                }
            }
            .alert("Couldn’t save jot", isPresented: $showingSaveError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Your draft is still here. Try saving again.")
            }
            .onAppear {
                isEditorFocused = true
            }
    }

    private func submit() {
        guard draft.canSubmit else { return }
        do {
            try draft.save(in: modelContext.container)
            isEditorFocused = true
        } catch {
            showingSaveError = true
        }
    }
}

#Preview("Empty scratchpad") {
    NavigationStack {
        ScratchpadView()
    }
    .modelContainer(for: Capture.self, inMemory: true)
}
