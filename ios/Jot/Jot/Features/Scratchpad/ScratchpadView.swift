import SwiftUI

struct ScratchpadView: View {
    var body: some View {
        Color(.systemBackground)
            .navigationTitle("Jot")
    }
}

#Preview("Empty scratchpad") {
    NavigationStack {
        ScratchpadView()
    }
}
