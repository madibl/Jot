import SwiftUI

struct ScratchpadView: View {
    @State private var draft = ""

    var body: some View {
        TextEditor(text: $draft)
            .font(.body)
            .padding(.horizontal, 16)
            .accessibilityLabel("Scratchpad")
            .navigationTitle("Jot")
    }
}

#Preview("Empty scratchpad") {
    NavigationStack {
        ScratchpadView()
    }
}
