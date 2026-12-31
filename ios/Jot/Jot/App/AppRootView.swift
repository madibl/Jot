import SwiftUI

struct AppRootView: View {
    var body: some View {
        NavigationStack {
            ScratchpadView()
        }
    }
}

#Preview("App launch") {
    AppRootView()
}
