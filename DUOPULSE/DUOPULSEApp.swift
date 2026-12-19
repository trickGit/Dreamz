import SwiftUI

@main
struct DUOPULSEApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

private struct ContentView: View {
    var body: some View {
        VStack(spacing: 12) {
            Text("DUOPULSE")
                .font(.largeTitle.weight(.bold))
            Text("Move. Track. Improve.")
                .font(.headline)
            Text("Project setup is ready. Product features are planned for a later phase.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
