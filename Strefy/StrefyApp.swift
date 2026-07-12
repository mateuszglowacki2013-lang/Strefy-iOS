import SwiftUI

@main
struct StrefyApp: App {
    init() {
        // Configure appearance
        UINavigationBar.appearance().isHidden = true
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .statusBar(hidden: false)
                .preferredColorScheme(.dark)
        }
    }
}
