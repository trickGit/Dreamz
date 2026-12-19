import SwiftUI

struct ActivityFormView: View {
    enum Mode {
        case create(ActivityKind)
        case edit(ActivityEntry)
    }

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let mode: Mode

    @State private var draft: ActivityDraft
    @State private var durationText: String
    @State private var distanceText: String
    @State private var notesText: String
    @State private var showingValidation = false
    @State private var errorMessage: String?

    init(mode: Mode) {
        self.mode = mode

        switch mode {
        case .create(let kind):
            _draft = State(initialValue: ActivityDraft(kind: kind))
            _durationText = State(initialValue: "")
            _distanceText = State(initialValue: "")
            _notesText = State(initialValue: "")
        case .edit(let entry):
            let restored = ActivityDraft(
                kind: entry.kind,
                performedAt: entry.performedAt,
                durationMinutes: entry.durationMinutes,
                intensity: entry.intensity,
                notes: entry.notes,
                muscleGroups: entry.muscleGroups,
                cardioType: entry.cardioType,
                distanceKm: entry.distanceKm
            )
            _draft = State(initialValue: restored)
            _durationText = State(initialValue: String(entry.durationMinutes))
            _distanceText = State(initialValue: entry.distanceKm.map { String($0) } ?? "")
            _notesText = State(initialValue: entry.notes ?? "")
        }
    }

    private var title: String {
        switch mode {
        case .create(let kind): return "Registrar \(kind.label)"
        case .edit(let entry): return "Editar \(entry.kind.label)"
        }
    }

    /// Texto digitado convertido para o rascunho validado antes de gravar.
    private var candidate: ActivityDraft {
        var result = draft
        result.durationMinutes = Int(durationText.trimmingCharacters(in: .whitespacesAndNewlines)) ?? -1
        result.notes = notesText

        guard draft.kind == .cardio else {
            result.distanceKm = nil
            return result
        }

        let trimmed = distanceText.trimmingCharacters(in: .whitespacesAndNewlines)
        result.distanceKm = trimmed.isEmpty
            ? nil
            : Double(trimmed.replacingOccurrences(of: ",", with: "."))
        return result
    }

    private var hasInvalidDistanceText: Bool {
        guard draft.kind == .cardio else { return false }
        let trimmed = distanceText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }
        return Double(trimmed.replacingOccurrences(of: ",", with: ".")) == nil
    }

    private var validationMessages: [String] {
        var messages = candidate.validationErrors()
        if hasInvalidDistanceText {
            messages.append("Informe uma distância válida (ex.: 5,2).")
        }
        return messages
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Atividade") {
                    HStack(spacing: 10) {
                        Image(systemName: draft.kind.symbolName)
                            .foregroundStyle(.tint)
                        Text(draft.kind.label)
                            .font(.headline)
                    }

                    if draft.kind == .strength {
                        MuscleGroupSelection(selection: $draft.muscleGroups)
                    } else {
                        Picker("Modalidade", selection: $draft.cardioType) {
                            Text("Selecione").tag(nil as CardioType?)
                            ForEach(CardioType.allCases, id: \.self) { type in
                                Text(type.label).tag(type as CardioType?)
                            }
                        }
                    }
                }

                Section("Detalhes") {
                    TextField("Duração em minutos", text: $durationText)
                        .keyboardType(.numberPad)

                    Picker("Intensidade", selection: $draft.intensity) {
                        ForEach(Intensity.allCases, id: \.self) { intensity in
                            Text(intensity.label).tag(intensity)
                        }
                    }
                    .pickerStyle(.segmented)

                    DatePicker(
                        "Data e hora",
                        selection: $draft.performedAt,
                        in: ...Date(),
                        displayedComponents: [.date, .hourAndMinute]
                    )

                    if draft.kind == .cardio {
                        TextField("Distância em km (opcional)", text: $distanceText)
                            .keyboardType(.decimalPad)
                    }
                }

                Section("Observações") {
                    TextEditor(text: $notesText)
                        .frame(minHeight: 80)
                }

                Section {
                    Text("Campos obrigatórios: duração, grupo muscular (força) e modalidade (cardio). Datas futuras não são permitidas.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salvar") { save() }
                }
            }
            .alert("Revise os campos", isPresented: $showingValidation) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(validationMessages.joined(separator: " "))
            }
            .alert("Erro ao salvar", isPresented: errorAlertBinding) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }

    private var errorAlertBinding: Binding<Bool> {
        Binding(
            get: { errorMessage != nil },
            set: { presented in
                if !presented { errorMessage = nil }
            }
        )
    }

    private func save() {
        guard validationMessages.isEmpty else {
            showingValidation = true
            return
        }

        switch mode {
        case .create:
            modelContext.insert(ActivityEntry(draft: candidate))
        case .edit(let entry):
            entry.apply(candidate)
        }

        do {
            try modelContext.save()
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

private struct MuscleGroupSelection: View {
    @Binding var selection: [MuscleGroup]

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 120))], spacing: 8) {
            ForEach(MuscleGroup.allCases, id: \.self) { group in
                let isSelected = selection.contains(group)
                Button {
                    if isSelected {
                        selection.removeAll { $0 == group }
                    } else {
                        selection.append(group)
                    }
                } label: {
                    Text(group.label)
                        .font(.subheadline)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(
                            isSelected
                                ? Color.accentColor.opacity(0.18)
                                : Color.secondary.opacity(0.08)
                        )
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
    }
}
