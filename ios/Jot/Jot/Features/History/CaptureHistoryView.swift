import SwiftData
import SwiftUI

struct CaptureHistoryView: View {
    @Query private var captures: [Capture]

    var body: some View {
        List {
            LabeledContent("Saved jots", value: captures.count.formatted())
        }
        .navigationTitle("History")
    }
}

#Preview("Capture history") {
    NavigationStack {
        CaptureHistoryView()
    }
    .modelContainer(for: Capture.self, inMemory: true)
}
