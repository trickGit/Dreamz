import SwiftData
import SwiftUI

@main
struct DUOPULSEApp: App {
    private let container: ModelContainer?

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
            if let container {
                RootTabView()
                    .modelContainer(container)
            } else {
                StoreFailureView()
            }
        }
    }
}

private struct StoreFailureView: View {
    var body: some View {
        ContentUnavailableView {
            Label("Armazenamento indisponível", systemImage: "exclamationmark.triangle")
        } description: {
            Text("Não foi possível abrir os dados locais do DUOPULSE. Reabra o aplicativo para tentar novamente.")
        }
    }
}
