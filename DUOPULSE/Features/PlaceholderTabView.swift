import SwiftUI

/// Estado provisório honesto: a área ainda não existe e não inventa dados.
struct PlaceholderTabView: View {
    let title: String
    let symbol: String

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

                Text("Esta área ainda está sendo preparada. Enquanto isso, registre e consulte suas atividades no Início e no Histórico.")
                    .font(.subheadline)
                    .foregroundStyle(DuoTheme.secondaryInk)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 320)

                Text("Próximo incremento")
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
