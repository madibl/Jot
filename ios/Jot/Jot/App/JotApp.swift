import SwiftData
import SwiftUI

@main struct JotApp: App {
    var body: some Scene {
        WindowGroup {
            AppRootView()
        }
        .modelContainer(for: [Capture.self, UnfinishedJot.self])
    }
}
