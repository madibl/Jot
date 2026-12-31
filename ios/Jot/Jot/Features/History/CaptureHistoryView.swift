import SwiftData
import SwiftUI

struct CaptureHistoryView: View {
    @Query(sort: \Capture.createdAt, order: .reverse) private var captures: [Capture]

    var body: some View {
        List(captures) { capture in
            NavigationLink {
                CaptureDetailView(capture: capture)
            } label: {
                VStack(alignment: .leading, spacing: 6) {
                    Text(verbatim: capture.text.trimmingCharacters(in: .whitespacesAndNewlines))
                        .font(.body)
                        .lineLimit(2)
                    Text(capture.createdAt, format: .dateTime.month().day().year().hour().minute())
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 6)
                .accessibilityElement(children: .combine)
            }
        }
        .listStyle(.plain)
        .overlay {
            if captures.isEmpty {
                ContentUnavailableView(
                    "No saved jots yet",
                    systemImage: "clock.arrow.circlepath",
                    description: Text("Save a jot from the scratchpad to see it here.")
                )
            }
        }
        .navigationTitle("History")
    }
}

#Preview("Capture history") {
    NavigationStack {
        CaptureHistoryView()
    }
    .modelContainer(for: Capture.self, inMemory: true) { result in
        guard let container = try? result.get() else { return }
        let date = Date(timeIntervalSince1970: 1_800_000_000)
        container.mainContext.insert(Capture(text: "Buy apples", createdAt: date))
        container.mainContext.insert(Capture(
            text: "Weekend plans\nPick up the bikes on Saturday morning.\nPack a picnic for the trail.",
            createdAt: date.addingTimeInterval(3600)
        ))
    }
}

#Preview("Empty history") {
    NavigationStack {
        CaptureHistoryView()
    }
    .modelContainer(for: Capture.self, inMemory: true)
}
