import SwiftUI

/// Incremento atual: apenas ações rápidas de registro.
/// Progresso semanal e estatísticas ficam para os próximos incrementos.
struct HomeView: View {
    @State private var showingStrength = false
    @State private var showingCardio = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Spacer()

                Text("DUOPULSE")
                    .font(.largeTitle.weight(.bold))

                Text("Move. Track. Improve.")
                    .font(.headline)
                    .foregroundStyle(.secondary)

                Spacer()

                Button {
                    showingStrength = true
                } label: {
                    Label("Registrar Força", systemImage: ActivityKind.strength.symbolName)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)

                Button {
                    showingCardio = true
                } label: {
                    Label("Registrar Cardio", systemImage: ActivityKind.cardio.symbolName)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)

                Text("Depois de registrar, acompanhe tudo na aba Histórico.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(24)
            .navigationTitle("Início")
            .sheet(isPresented: $showingStrength) {
                ActivityFormView(mode: .create(.strength))
            }
            .sheet(isPresented: $showingCardio) {
                ActivityFormView(mode: .create(.cardio))
            }
        }
    }
}
