import SwiftUI

struct CaptureDetailView: View {
    let capture: Capture

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(capture.createdAt, format: .dateTime.month(.wide).day().year().hour().minute())
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .accessibilityLabel("Created \(capture.createdAt.formatted(date: .long, time: .shortened))")

                Text(verbatim: capture.text)
                    .font(.body)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .navigationTitle("Jot")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview("Saved jot") {
    NavigationStack {
        CaptureDetailView(capture: Capture(
            text: "Weekend plans\n\n  Pick up the bikes.\n  Pack a picnic.\n\nMeet at the trailhead at 10.",
            createdAt: Date(timeIntervalSince1970: 1_800_000_000)
        ))
    }
}
