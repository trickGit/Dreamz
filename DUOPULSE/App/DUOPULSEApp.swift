import SwiftData
import SwiftUI

@main
struct DUOPULSEApp: App {
    private let container: ModelContainer?
    @StateObject private var preferences = PreferencesStore()

    init() {
        do {
            container = try ModelContainerFactory.makeLocal()
        } catch {
            container = nil
            NSLog("DUOPULSE: falha ao abrir o armazenamento local: \(error.localizedDescription)")
        }
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if let container {
                    RootTabView()
                        .modelContainer(container)
                } else {
                    StoreFailureView()
                }
            }
            .environmentObject(preferences)
            .environment(\.appLanguage, preferences.resolvedLanguage)
            .environment(\.locale, preferences.resolvedLanguage.locale)
            .preferredColorScheme(preferences.appearance.colorScheme)
        }
    }
}

private struct StoreFailureView: View {
    @Environment(\.appLanguage) private var language

    var body: some View {
        ContentUnavailableView {
            Label(language.text("store.failure.title"), systemImage: "exclamationmark.triangle")
        } description: {
            Text(language.text("store.failure.message"))
        }
    }
}
