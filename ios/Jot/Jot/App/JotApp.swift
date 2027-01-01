import SwiftData
import SwiftUI

@main struct JotApp: App {
    @State private var container: ModelContainer?
    @State private var openFailed = false

    var body: some Scene {
        WindowGroup {
            if let container {
                AppRootView()
                    .modelContainer(container)
            } else if openFailed {
                ContentUnavailableView {
                    Label("Couldn’t open Jot", systemImage: "externaldrive.badge.exclamationmark")
                } description: {
                    Text("Check that your device has free storage, then try again. Jot hasn’t reset your data.")
                } actions: {
                    Button("Try again", action: openStore)
                }
            } else {
                ProgressView("Opening Jot…")
                    .task { openStore() }
            }
        }
    }

    private func openStore() {
        guard container == nil else { return }
        do {
            container = try ModelContainer(for: Capture.self, UnfinishedJot.self)
        } catch {
            openFailed = true
        }
    }
}
