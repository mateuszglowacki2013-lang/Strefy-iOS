import SwiftUI

struct OfflineView: View {
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Black background
                Color.black.ignoresSafeArea()

                // Dead tree image
                if let uiImage = UIImage(named: "TreeImage") {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: geometry.size.width, maxHeight: geometry.size.height * 0.8)
                } else {
                    // Fallback if image not found
                    Color.black
                }

                // "no internet connection" text at bottom
                VStack {
                    Spacer()
                    Text("no internet connection")
                        .font(.system(size: 18, design: .monospaced))
                        .foregroundColor(.white)
                        .padding(.bottom, 64)
                }
            }
        }
    }
}
