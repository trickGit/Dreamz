import SwiftUI

/// Início acolhedor, sem métricas ou progresso fictícios.
/// O progresso semanal real entra em um incremento posterior.
struct HomeView: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @State private var showingStrength = false
    @State private var showingCardio = false

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Bom dia"
        case 12..<18: return "Boa tarde"
        default: return "Boa noite"
        }
    }

    private var todayTitle: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "pt_BR")
        formatter.dateFormat = "EEEE, d 'de' MMMM"
        return formatter.string(from: Date())
    }

    private var actionColumns: [GridItem] {
        dynamicTypeSize.isAccessibilitySize
            ? [GridItem(.flexible())]
            : [GridItem(.flexible()), GridItem(.flexible())]
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    heroCard

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Como você quer se mover hoje?")
                            .font(.headline)
                            .foregroundStyle(DuoTheme.ink)

                        LazyVGrid(columns: actionColumns, spacing: 12) {
                            HomeActionCard(kind: .strength) {
                                showingStrength = true
                            }
                            HomeActionCard(kind: .cardio) {
                                showingCardio = true
                            }
                        }
                    }

                    restCard
                }
                .padding(20)
            }
            .background(DuoTheme.background.ignoresSafeArea())
            .navigationTitle("Início")
            .sheet(isPresented: $showingStrength) {
                ActivityFormView(mode: .create(.strength))
            }
            .sheet(isPresented: $showingCardio) {
                ActivityFormView(mode: .create(.cardio))
            }
        }
        .tint(DuoTheme.interactive)
    }

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                DuoIconBadge(
                    symbol: "figure.mind.and.body",
                    tint: DuoTheme.onPrimary,
                    background: DuoTheme.primary,
                    size: 54
                )

                Spacer(minLength: 12)

                Text(todayTitle)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(DuoTheme.secondaryInk)
                    .multilineTextAlignment(.trailing)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("\(greeting), que bom ter você aqui.")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(DuoTheme.ink)

                Text("Registre seu movimento de hoje. Sem pressa e sem cobrança: cada sessão conta.")
                    .font(.subheadline)
                    .foregroundStyle(DuoTheme.secondaryInk)
            }
        }
        .padding(DuoTheme.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            DuoTheme.surface,
            in: RoundedRectangle(cornerRadius: DuoTheme.cardRadius, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: DuoTheme.cardRadius, style: .continuous)
                .stroke(DuoTheme.separator, lineWidth: 1)
        }
    }

    private var restCard: some View {
        HStack(alignment: .top, spacing: 12) {
            DuoIconBadge(
                symbol: "leaf.fill",
                tint: DuoTheme.doubleDay,
                background: DuoTheme.doubleDaySoft,
                size: 40
            )

            VStack(alignment: .leading, spacing: 3) {
                Text("Descanso também faz parte")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(DuoTheme.ink)

                Text("Registre quando fizer sentido para você. O histórico guarda cada sessão.")
                    .font(.footnote)
                    .foregroundStyle(DuoTheme.secondaryInk)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            DuoTheme.surface,
            in: RoundedRectangle(cornerRadius: DuoTheme.cardRadius, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: DuoTheme.cardRadius, style: .continuous)
                .stroke(DuoTheme.separator, lineWidth: 1)
        }
    }
}

private struct HomeActionCard: View {
    let kind: ActivityKind
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 14) {
                DuoIconBadge(
                    symbol: kind.symbolName,
                    tint: kind.accentColor,
                    background: DuoTheme.surface.opacity(0.55),
                    size: 46
                )

                VStack(alignment: .leading, spacing: 3) {
                    Text("Registrar")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(DuoTheme.secondaryInk)
                    Text(kind.label)
                        .font(.headline)
                        .foregroundStyle(DuoTheme.ink)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 132, alignment: .topLeading)
            .padding(16)
            .background(
                kind.softColor,
                in: RoundedRectangle(cornerRadius: DuoTheme.cardRadius, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: DuoTheme.cardRadius, style: .continuous)
                    .stroke(kind.accentColor.opacity(0.24), lineWidth: 1)
            }
            .contentShape(RoundedRectangle(cornerRadius: DuoTheme.cardRadius, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Registrar \(kind.label)")
        .accessibilityHint("Abre o formulário de \(kind.label.lowercased()).")
    }
}
