import SwiftUI

struct RootTabView: View {
    @Environment(\.appLanguage) private var language

    init() {
        DuoTheme.configureAppearance()
    }

    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label(language.text("tab.home"), systemImage: "house") }

            HistoryView()
                .tabItem { Label(language.text("tab.history"), systemImage: "clock.arrow.circlepath") }

            PlaceholderTabView(title: language.text("tab.statistics"), symbol: "chart.bar")
                .tabItem { Label(language.text("tab.statistics"), systemImage: "chart.bar") }

            SettingsView()
                .tabItem { Label(language.text("tab.settings"), systemImage: "gearshape") }
        }
        .tint(DuoTheme.interactive)
    }
}
