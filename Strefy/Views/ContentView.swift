import SwiftUI

struct ContentView: View {
    @State private var currentScreen: Screen = .splash

    enum Screen {
        case splash
        case webview
        case offline
    }

    var body: some View {
        Group {
            switch currentScreen {
            case .splash:
                SplashScreenView {
                    // On splash complete, check network
                    if NetworkMonitor.shared.checkConnection() {
                        withAnimation {
                            currentScreen = .webview
                        }
                    } else {
                        withAnimation {
                            currentScreen = .offline
                        }
                    }
                }
                .transition(.opacity)

            case .webview:
                WebViewScreen(url: "https://strefy.lovable.app")
                    .transition(.opacity)
                    .ignoresSafeArea()

            case .offline:
                OfflineView()
                    .transition(.opacity)
            }
        }
    }
}
