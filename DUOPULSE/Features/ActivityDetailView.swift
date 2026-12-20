import SwiftData
import SwiftUI

struct ActivityDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appLanguage) private var language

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
        .navigationTitle(snapshot.summaryTitle(in: language))
        .navigationBarTitleDisplayMode(.inline)
        .tint(DuoTheme.interactive)
        .toolbar {
            if !isDeleted {
                Button(language.text("detail.edit")) { showingEdit = true }
            }
        }
        .confirmationDialog(
            language.text("detail.delete.title"),
            isPresented: $showingDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button(language.text("detail.delete.button"), role: .destructive) { delete() }
            Button(language.text("form.cancel"), role: .cancel) {}
        } message: {
            Text(language.text("detail.delete.message"))
        }
        .sheet(isPresented: $showingEdit, onDismiss: refreshSnapshot) {
            ActivityFormView(mode: .edit(entry))
        }
        .alert(language.text("detail.deleteError.title"), isPresented: errorAlertBinding) {
            Button(language.text("common.ok"), role: .cancel) {}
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
                        Text(snapshot.summaryTitle(in: language))
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(DuoTheme.ink)
                        Text(headerSubtitle)
                            .font(.subheadline)
                            .foregroundStyle(DuoTheme.secondaryInk)
                    }
                }
                .padding(.vertical, 6)
            }
            .listRowBackground(DuoTheme.surface)

            Section {
                LabeledContent(
                    language.text("detail.field.date"),
                    value: rules.dayTitle(for: snapshot.performedAt, locale: language.locale)
                )
                LabeledContent(
                    language.text("detail.field.time"),
                    value: rules.timeTitle(for: snapshot.performedAt, locale: language.locale)
                )
                LabeledContent(
                    language.text("detail.field.duration"),
                    value: AppFormatting.minutes(snapshot.durationMinutes, in: language)
                )
                LabeledContent(
                    language.text("detail.field.intensity"),
                    value: snapshot.intensity.label(language)
                )
            } header: {
                sectionHeader(language.text("detail.section.details"))
            }
            .listRowBackground(DuoTheme.surface)

            if snapshot.kind == .strength {
                Section {
                    ForEach(snapshot.muscleGroups, id: \.self) { group in
                        Text(group.label(language))
                            .foregroundStyle(DuoTheme.ink)
                    }
                } header: {
                    sectionHeader(language.text("detail.section.muscleGroups"))
                }
                .listRowBackground(DuoTheme.surface)
            } else {
                Section {
                    LabeledContent(
                        language.text("detail.field.modality"),
                        value: snapshot.cardioType?.label(language) ?? "—"
                    )
                    if let distanceKm = snapshot.distanceKm {
                        LabeledContent(
                            language.text("detail.field.distance"),
                            value: AppFormatting.distanceKm(distanceKm, in: language)
                        )
                    }
                } header: {
                    sectionHeader(language.text("detail.section.cardio"))
                }
                .listRowBackground(DuoTheme.surface)
            }

            Section {
                if let notes = snapshot.notes {
                    Text(verbatim: notes)
                        .foregroundStyle(DuoTheme.ink)
                } else {
                    Text(language.text("detail.noNotes"))
                        .foregroundStyle(DuoTheme.secondaryInk)
                }
            } header: {
                sectionHeader(language.text("detail.section.notes"))
            }
            .listRowBackground(DuoTheme.surface)

            Section {
                Button(language.text("detail.deleteActivity"), role: .destructive) {
                    showingDeleteConfirmation = true
                }
            }
            .listRowBackground(DuoTheme.surface)
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(DuoTheme.background)
    }

    private var headerSubtitle: String {
        let kind = snapshot.kind.label(language)
        let date = rules.dayTitle(for: snapshot.performedAt, locale: language.locale)
        return "\(kind) · \(date)"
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
}
