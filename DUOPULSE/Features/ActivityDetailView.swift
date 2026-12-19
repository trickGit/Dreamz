import SwiftData
import SwiftUI

struct ActivityDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let entry: ActivityEntry

    /// O detalhe é renderizado a partir desta cópia em valores. Assim nenhuma
    /// re-renderização durante a exclusão acessa o modelo já removido do contexto.
    @State private var snapshot: ActivityEntrySnapshot
    @State private var showingEdit = false
    @State private var showingDeleteConfirmation = false
    @State private var isDeleted = false
    @State private var errorMessage: String?

    private let rules = DateRules()

    init(entry: ActivityEntry) {
        self.entry = entry
        _snapshot = State(initialValue: ActivityEntrySnapshot(entry: entry))
    }

    var body: some View {
        Group {
            if isDeleted {
                Color.clear
            } else {
                detailContent
            }
        }
        .background(DuoTheme.background.ignoresSafeArea())
        .navigationTitle(snapshot.summaryTitle)
        .navigationBarTitleDisplayMode(.inline)
        .tint(DuoTheme.interactive)
        .toolbar {
            if !isDeleted {
                Button("Editar") { showingEdit = true }
            }
        }
        .confirmationDialog(
            "Excluir esta atividade?",
            isPresented: $showingDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Excluir", role: .destructive) { delete() }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("A atividade será removida do histórico. Esta ação não pode ser desfeita.")
        }
        .sheet(isPresented: $showingEdit, onDismiss: refreshSnapshot) {
            ActivityFormView(mode: .edit(entry))
        }
        .alert("Erro ao excluir", isPresented: errorAlertBinding) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "")
        }
    }

    private var detailContent: some View {
        List {
            Section {
                HStack(spacing: 14) {
                    DuoIconBadge(
                        symbol: snapshot.kind.symbolName,
                        tint: snapshot.kind.accentColor,
                        background: snapshot.kind.softColor,
                        size: 56
                    )

                    VStack(alignment: .leading, spacing: 4) {
                        Text(snapshot.summaryTitle)
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(DuoTheme.ink)
                        Text("\(snapshot.kind.label) · \(rules.dayTitle(for: snapshot.performedAt))")
                            .font(.subheadline)
                            .foregroundStyle(DuoTheme.secondaryInk)
                    }
                }
                .padding(.vertical, 6)
            }
            .listRowBackground(DuoTheme.surface)

            Section {
                LabeledContent("Data", value: rules.dayTitle(for: snapshot.performedAt))
                LabeledContent("Hora", value: rules.timeTitle(for: snapshot.performedAt))
                LabeledContent("Duração", value: "\(snapshot.durationMinutes) min")
                LabeledContent("Intensidade", value: snapshot.intensity.label)
            } header: {
                sectionHeader("Detalhes")
            }
            .listRowBackground(DuoTheme.surface)

            if snapshot.kind == .strength {
                Section {
                    ForEach(snapshot.muscleGroups, id: \.self) { group in
                        Text(group.label)
                            .foregroundStyle(DuoTheme.ink)
                    }
                } header: {
                    sectionHeader("Grupos musculares")
                }
                .listRowBackground(DuoTheme.surface)
            } else {
                Section {
                    LabeledContent("Modalidade", value: snapshot.cardioType?.label ?? "—")
                    if let distanceKm = snapshot.distanceKm {
                        LabeledContent("Distância", value: "\(formattedDistance(distanceKm)) km")
                    }
                } header: {
                    sectionHeader("Cardio")
                }
                .listRowBackground(DuoTheme.surface)
            }

            Section {
                if let notes = snapshot.notes {
                    Text(notes)
                        .foregroundStyle(DuoTheme.ink)
                } else {
                    Text("Sem observações.")
                        .foregroundStyle(DuoTheme.secondaryInk)
                }
            } header: {
                sectionHeader("Observações")
            }
            .listRowBackground(DuoTheme.surface)

            Section {
                Button("Excluir atividade", role: .destructive) {
                    showingDeleteConfirmation = true
                }
            }
            .listRowBackground(DuoTheme.surface)
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(DuoTheme.background)
    }

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(DuoTheme.ink)
            .textCase(nil)
    }

    private var errorAlertBinding: Binding<Bool> {
        Binding(
            get: { errorMessage != nil },
            set: { presented in
                if !presented { errorMessage = nil }
            }
        )
    }

    private func refreshSnapshot() {
        guard !isDeleted else { return }
        snapshot = ActivityEntrySnapshot(entry: entry)
    }

    private func delete() {
        // Marca a tela como excluída e para de renderizar o conteúdo antes de
        // remover o modelo do contexto. O body só lê o snapshot em valores.
        isDeleted = true
        showingEdit = false
        modelContext.delete(entry)

        do {
            try modelContext.save()
            dismiss()
        } catch {
            modelContext.rollback()
            isDeleted = false
            errorMessage = error.localizedDescription
        }
    }

    private func formattedDistance(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 2
        return formatter.string(from: NSNumber(value: value)) ?? String(value)
    }
}
