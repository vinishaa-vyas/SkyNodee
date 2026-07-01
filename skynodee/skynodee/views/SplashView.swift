import SwiftUI

struct SplashView: View {
    @State private var isActive = false
    @State private var logoScale: CGFloat = 0.6
    @State private var logoOpacity = 0.0

    var body: some View {
        if isActive {
            ContentView() // Navigate to your main weather UI
        } else {
            ZStack {
                LinearGradient(gradient: Gradient(colors: [Color.blue, Color.cyan]),
                               startPoint: .topLeading,
                               endPoint: .bottomTrailing)
                    .ignoresSafeArea()

                VStack {
                    Image(systemName: "cloud.sun.fill") // Must be in Assets.xcassets
                        .resizable()
                        .scaledToFit()
                        .frame(width: 150, height: 150)
                        .scaleEffect(logoScale)
                        .opacity(logoOpacity)
                        .onAppear {
                            withAnimation(.easeIn(duration: 1.0)) {
                                self.logoOpacity = 1.0
                                self.logoScale = 1.0
                            }
                        }

                    Text("Skynode")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                        .opacity(logoOpacity)
                        .transition(.opacity)
                }
            }
            .onAppear {
                // Switch to main view after 2 seconds
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    withAnimation {
                        self.isActive = true
                    }
                }
            }
        }
    }
}

#Preview {
    SplashView()
}
