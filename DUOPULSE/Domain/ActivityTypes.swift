import Foundation

// MARK: - Tipos de domínio

enum ActivityKind: String, CaseIterable {
    case strength
    case cardio

    /// Atalho em português para chamadas legadas; a interface usa `label(_:)`.
    var label: String { label(.ptBR) }

    func label(_ language: AppLanguage) -> String {
        switch self {
        case .strength: return language.text("activity.kind.strength")
        case .cardio: return language.text("activity.kind.cardio")
        }
    }

    var symbolName: String {
        switch self {
        case .strength: return "dumbbell.fill"
        case .cardio: return "figure.run"
        }
    }
}

enum Intensity: String, CaseIterable {
    case light
    case normal
    case intense

    var label: String { label(.ptBR) }

    func label(_ language: AppLanguage) -> String {
        switch self {
        case .light: return language.text("intensity.light")
        case .normal: return language.text("intensity.normal")
        case .intense: return language.text("intensity.intense")
        }
    }
}

enum MuscleGroup: String, CaseIterable {
    case chest
    case back
    case shoulders
    case biceps
    case triceps
    case legs
    case abs
    case fullBody
    case other

    var label: String { label(.ptBR) }

    func label(_ language: AppLanguage) -> String {
        switch self {
        case .chest: return language.text("muscle.chest")
        case .back: return language.text("muscle.back")
        case .shoulders: return language.text("muscle.shoulders")
        case .biceps: return language.text("muscle.biceps")
        case .triceps: return language.text("muscle.triceps")
        case .legs: return language.text("muscle.legs")
        case .abs: return language.text("muscle.abs")
        case .fullBody: return language.text("muscle.fullBody")
        case .other: return language.text("muscle.other")
        }
    }
}

enum CardioType: String, CaseIterable {
    case running
    case walking
    case treadmill
    case cycling
    case elliptical
    case other

    var label: String { label(.ptBR) }

    func label(_ language: AppLanguage) -> String {
        switch self {
        case .running: return language.text("cardio.running")
        case .walking: return language.text("cardio.walking")
        case .treadmill: return language.text("cardio.treadmill")
        case .cycling: return language.text("cardio.cycling")
        case .elliptical: return language.text("cardio.elliptical")
        case .other: return language.text("cardio.other")
        }
    }
}

// MARK: - Rascunho validado antes de persistir

/// Estado de entrada do formulário. Não é persistido: serve para validar antes de gravar.
struct ActivityDraft {
    var kind: ActivityKind
    var performedAt: Date
    var durationMinutes: Int
    var intensity: Intensity
    var notes: String?
    var muscleGroups: [MuscleGroup]
    var cardioType: CardioType?
    var distanceKm: Double?

    init(
        kind: ActivityKind = .strength,
        performedAt: Date = Date(),
        durationMinutes: Int = 0,
        intensity: Intensity = .normal,
        notes: String? = nil,
        muscleGroups: [MuscleGroup] = [],
        cardioType: CardioType? = nil,
        distanceKm: Double? = nil
    ) {
        self.kind = kind
        self.performedAt = performedAt
        self.durationMinutes = durationMinutes
        self.intensity = intensity
        self.notes = notes
        self.muscleGroups = muscleGroups
        self.cardioType = cardioType
        self.distanceKm = distanceKm
    }

    /// Texto vazio ou só espaços vira `nil`, para não ocupar banco com ruído.
    var normalizedNotes: String? {
        guard let trimmed = notes?.trimmingCharacters(in: .whitespacesAndNewlines),
              !trimmed.isEmpty else { return nil }
        return trimmed
    }

    /// Atalho em português para chamadas legadas; a interface informa o idioma resolvido.
    func validationErrors(now: Date = Date(), language: AppLanguage = .ptBR) -> [String] {
        var errors: [String] = []

        if durationMinutes <= 0 {
            errors.append(language.text("validation.durationPositive"))
        }

        if performedAt > now {
            errors.append(language.text("validation.futureDate"))
        }

        switch kind {
        case .strength:
            if muscleGroups.isEmpty {
                errors.append(language.text("validation.muscleRequired"))
            }
        case .cardio:
            if cardioType == nil {
                errors.append(language.text("validation.cardioRequired"))
            }
        }

        if let distanceKm, (!distanceKm.isFinite || distanceKm < 0) {
            errors.append(language.text("validation.distanceInvalid"))
        }

        return errors
    }
}

/// Título de resumo compartilhado entre a entidade e o snapshot do detalhe.
/// A tradução acontece só na exibição; os `rawValue` persistidos não mudam.
enum ActivitySummary {
    static func title(
        kind: ActivityKind,
        muscleGroups: [MuscleGroup],
        cardioType: CardioType?,
        in language: AppLanguage
    ) -> String {
        switch kind {
        case .strength:
            let names = muscleGroups.map { $0.label(language) }.joined(separator: ", ")
            return names.isEmpty ? kind.label(language) : names
        case .cardio:
            return cardioType?.label(language) ?? kind.label(language)
        }
    }
}
