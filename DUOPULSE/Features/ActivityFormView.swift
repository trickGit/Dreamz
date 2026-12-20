import SwiftUI

struct ActivityFormView: View {
    enum Mode {
        case create(ActivityKind)
        case edit(ActivityEntry)
    }

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appLanguage) private var language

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
        case .create(let kind):
            return language.format("form.title.register", kind.label(language))
        case .edit(let entry):
            return language.format("form.title.edit", entry.kind.label(language))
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
        var messages = candidate.validationErrors(now: Date(), language: language)
        if hasInvalidDistanceText {
            messages.append(language.text("validation.distanceTextInvalid"))
        }
        return messages
    }

    private var kindHint: String {
        switch draft.kind {
        case .strength:
            return language.text("form.hint.strength")
        case .cardio:
            return language.text("form.hint.cardio")
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack(spacing: 12) {
                        DuoIconBadge(
                            symbol: draft.kind.symbolName,
                            tint: draft.kind.accentColor,
                            background: draft.kind.softColor,
                            size: 48
                        )

                        VStack(alignment: .leading, spacing: 3) {
                            Text(draft.kind.label(language))
                                .font(.headline)
                                .foregroundStyle(DuoTheme.ink)
                            Text(kindHint)
                                .font(.caption)
                                .foregroundStyle(DuoTheme.secondaryInk)
                        }
                    }
                    .padding(.vertical, 4)

                    if draft.kind == .strength {
                        MuscleGroupSelection(
                            selection: $draft.muscleGroups,
                            tint: draft.kind.accentColor
                        )
                    } else {
                        Picker(language.text("form.modality"), selection: $draft.cardioType) {
                            Text(language.text("form.cardio.placeholder")).tag(nil as CardioType?)
                            ForEach(CardioType.allCases, id: \.self) { type in
                                Text(type.label(language)).tag(type as CardioType?)
                            }
                        }
                    }
                } header: {
                    sectionHeader(language.text("form.section.activity"))
                }
                .listRowBackground(DuoTheme.surface)

                Section {
                    TextField(language.text("form.duration"), text: $durationText)
                        .keyboardType(.numberPad)

                    Picker(language.text("form.intensity"), selection: $draft.intensity) {
                        ForEach(Intensity.allCases, id: \.self) { intensity in
                            Text(intensity.label(language)).tag(intensity)
                        }
                    }
                    .pickerStyle(.segmented)
                    .tint(DuoTheme.primary)

                    DatePicker(
                        language.text("form.datetime"),
                        selection: $draft.performedAt,
                        in: ...Date(),
                        displayedComponents: [.date, .hourAndMinute]
                    )

                    if draft.kind == .cardio {
                        HStack(spacing: 8) {
                            Text(language.text("form.distance"))
                            OptionalBadge()
                            Spacer(minLength: 8)
                            TextField(language.text("form.distance.placeholder"), text: $distanceText)
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                            Text(language.text("form.distance.unit"))
                                .foregroundStyle(DuoTheme.secondaryInk)
                        }
                    }
                } header: {
                    sectionHeader(language.text("form.section.details"))
                }
                .listRowBackground(DuoTheme.surface)

                Section {
                    TextEditor(text: $notesText)
                        .frame(minHeight: 100)
                        .scrollContentBackground(.hidden)
                        .padding(8)
                        .background(
                            DuoTheme.surfaceMuted,
                            in: RoundedRectangle(
                                cornerRadius: DuoTheme.controlRadius,
                                style: .continuous
                            )
                        )
                } header: {
                    HStack {
                        sectionHeader(language.text("form.section.notes"))
                        Spacer()
                        OptionalBadge()
                    }
                    .textCase(nil)
                }
                .listRowBackground(DuoTheme.surface)

                Section {
                    Text(language.text("form.footer.rules"))
                        .font(.caption)
                        .foregroundStyle(DuoTheme.secondaryInk)
                }
                .listRowBackground(Color.clear)
            }
            .scrollContentBackground(.hidden)
            .background(DuoTheme.background)
            .tint(DuoTheme.interactive)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(language.text("form.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(language.text("form.save")) { save() }
                        .fontWeight(.semibold)
                }
            }
            .alert(language.text("form.validation.title"), isPresented: $showingValidation) {
                Button(language.text("common.ok"), role: .cancel) {}
            } message: {
                Text(validationMessages.joined(separator: " "))
            }
            .alert(language.text("form.saveError.title"), isPresented: errorAlertBinding) {
                Button(language.text("common.ok"), role: .cancel) {}
            } message: {
                Text(errorMessage ?? "")
            }
        }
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
    let tint: Color

    @Environment(\.appLanguage) private var language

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
                    HStack(spacing: 6) {
                        Text(group.label(language))
                            .font(.subheadline.weight(isSelected ? .semibold : .regular))
                        if isSelected {
                            Image(systemName: "checkmark")
                                .font(.caption.weight(.bold))
                        }
                    }
                    .foregroundStyle(isSelected ? tint : DuoTheme.ink)
                    .frame(maxWidth: .infinity, minHeight: DuoTheme.minTouch)
                    .padding(.horizontal, 10)
                    .background(
                        isSelected ? tint.opacity(0.14) : DuoTheme.surfaceMuted,
                        in: Capsule()
                    )
                    .overlay {
                        Capsule()
                            .stroke(isSelected ? tint.opacity(0.38) : Color.clear, lineWidth: 1)
                    }
                    .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(group.label(language))
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
    }
}
