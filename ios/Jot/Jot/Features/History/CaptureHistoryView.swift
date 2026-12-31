import SwiftUI

struct CaptureHistoryView: View {
    var body: some View {
        Color(.systemBackground)
            .navigationTitle("History")
    }
}

#Preview("Capture history") {
    NavigationStack {
        CaptureHistoryView()
    }
}
