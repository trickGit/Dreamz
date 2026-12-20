import SwiftUI

/// Estado provisório honesto: a área ainda não existe e não inventa dados.
struct PlaceholderTabView: View {
    let title: String
    let symbol: String

    @Environment(\.appLanguage) private var language

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Spacer()

                DuoIconBadge(
                    symbol: symbol,
                    tint: DuoTheme.interactive,
                    background: DuoTheme.surfaceMuted,
                    size: 64
                )

                Text(title)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(DuoTheme.ink)

                Text(language.text("placeholder.message"))
                    .font(.subheadline)
                    .foregroundStyle(DuoTheme.secondaryInk)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 320)

                Text(language.text("placeholder.nextIncrement"))
                    .font(.caption.weight(.medium))
                    .foregroundStyle(DuoTheme.secondaryInk)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(DuoTheme.surfaceMuted, in: Capsule())

                Spacer()
                Spacer()
            }
            .padding(24)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(DuoTheme.background.ignoresSafeArea())
            .navigationTitle(title)
        }
        .tint(DuoTheme.interactive)
    }
}
