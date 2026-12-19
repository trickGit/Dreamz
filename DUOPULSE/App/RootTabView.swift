import SwiftUI

struct RootTabView: View {
    init() {
        DuoTheme.configureAppearance()
    }

    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("Início", systemImage: "house") }

            HistoryView()
                .tabItem { Label("Histórico", systemImage: "clock.arrow.circlepath") }

            PlaceholderTabView(title: "Estatísticas", symbol: "chart.bar")
                .tabItem { Label("Estatísticas", systemImage: "chart.bar") }

            PlaceholderTabView(title: "Ajustes", symbol: "gearshape")
                .tabItem { Label("Ajustes", systemImage: "gearshape") }
        }
        .tint(DuoTheme.interactive)
    }
}
