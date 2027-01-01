import SwiftUI
import UIKit

struct CaptureDetailView: View {
    let capture: Capture

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(capture.createdAt, format: .dateTime.month(.wide).day().year().hour().minute())
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .accessibilityLabel("Created \(capture.createdAt.formatted(date: .long, time: .shortened))")

                SelectableCaptureText(text: capture.text)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .navigationTitle("Jot")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// Use native selection handles so readers can copy just part of a jot.
private struct SelectableCaptureText: UIViewRepresentable {
    let text: String

    func makeUIView(context: Context) -> UITextView {
        let view = UITextView()
        view.isEditable = false
        view.isSelectable = true
        view.isScrollEnabled = false
        view.backgroundColor = .clear
        view.font = .preferredFont(forTextStyle: .body)
        view.adjustsFontForContentSizeCategory = true
        view.textContainerInset = .zero
        view.textContainer.lineFragmentPadding = 0
        return view
    }

    func updateUIView(_ view: UITextView, context: Context) {
        if view.text != text {
            view.text = text
        }
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: UITextView, context: Context) -> CGSize? {
        guard let width = proposal.width else { return nil }
        return uiView.sizeThatFits(CGSize(width: width, height: .greatestFiniteMagnitude))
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
