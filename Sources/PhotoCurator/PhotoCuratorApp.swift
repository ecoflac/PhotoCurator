import SwiftUI

@main
struct PhotoCuratorApp: App {
    var body: some Scene {
        WindowGroup {
            DashboardView()
                .frame(minWidth: 900, minHeight: 620)
        }
        .windowStyle(.hiddenTitleBar)
    }
}
