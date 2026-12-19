import Foundation

// MARK: - Tipos de domínio

enum ActivityKind: String, CaseIterable {
    case strength
    case cardio

    var label: String {
        switch self {
        case .strength: return "Força"
        case .cardio: return "Cardio"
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

    var label: String {
        switch self {
        case .light: return "Leve"
        case .normal: return "Normal"
        case .intense: return "Intensa"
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

    var label: String {
        switch self {
        case .chest: return "Peito"
        case .back: return "Costas"
        case .shoulders: return "Ombros"
        case .biceps: return "Bíceps"
        case .triceps: return "Tríceps"
        case .legs: return "Pernas"
        case .abs: return "Abdômen"
        case .fullBody: return "Corpo inteiro"
        case .other: return "Outro"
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

    var label: String {
        switch self {
        case .running: return "Corrida"
        case .walking: return "Caminhada"
        case .treadmill: return "Esteira"
        case .cycling: return "Ciclismo"
        case .elliptical: return "Elíptico"
        case .other: return "Outro"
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

    func validationErrors(now: Date = Date()) -> [String] {
        var errors: [String] = []

        if durationMinutes <= 0 {
            errors.append("Informe uma duração maior que zero.")
        }

        if performedAt > now {
            errors.append("Não é possível registrar uma atividade com data futura.")
        }

        switch kind {
        case .strength:
            if muscleGroups.isEmpty {
                errors.append("Selecione ao menos um grupo muscular.")
            }
        case .cardio:
            if cardioType == nil {
                errors.append("Selecione a modalidade de cardio.")
            }
        }

        if let distanceKm, (!distanceKm.isFinite || distanceKm < 0) {
            errors.append("Informe uma distância válida (maior ou igual a zero).")
        }

        return errors
    }
}
