import Foundation
import SwiftData

/// Entidade única de atividade. Enums são persistidos como `rawValue` para evitar
/// problemas de predicado/migração com enums no SwiftData do iOS 17.
@Model
final class ActivityEntry {
    var id: UUID = UUID()
    var kindRaw: String = ActivityKind.strength.rawValue
    var performedAt: Date = Date()
    var durationMinutes: Int = 0
    var intensityRaw: String = Intensity.normal.rawValue
    var notes: String?
    var createdAt: Date = Date()
    var updatedAt: Date = Date()

    // Força
    var muscleGroupRaws: [String] = []

    // Cardio
    var cardioTypeRaw: String?
    var distanceKm: Double?

    init(
        id: UUID = UUID(),
        kind: ActivityKind = .strength,
        performedAt: Date = Date(),
        durationMinutes: Int = 0,
        intensity: Intensity = .normal,
        notes: String? = nil,
        muscleGroups: [MuscleGroup] = [],
        cardioType: CardioType? = nil,
        distanceKm: Double? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.kindRaw = kind.rawValue
        self.performedAt = performedAt
        self.durationMinutes = durationMinutes
        self.intensityRaw = intensity.rawValue
        self.notes = notes
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.muscleGroupRaws = kind == .strength ? muscleGroups.map(\.rawValue) : []
        self.cardioTypeRaw = kind == .cardio ? cardioType?.rawValue : nil
        self.distanceKm = kind == .cardio ? distanceKm : nil
    }

    convenience init(draft: ActivityDraft, now: Date = Date()) {
        self.init(
            kind: draft.kind,
            performedAt: draft.performedAt,
            durationMinutes: draft.durationMinutes,
            intensity: draft.intensity,
            notes: draft.normalizedNotes,
            muscleGroups: draft.muscleGroups,
            cardioType: draft.cardioType,
            distanceKm: draft.distanceKm,
            createdAt: now,
            updatedAt: now
        )
    }

    func apply(_ draft: ActivityDraft, now: Date = Date()) {
        kindRaw = draft.kind.rawValue
        performedAt = draft.performedAt
        durationMinutes = draft.durationMinutes
        intensityRaw = draft.intensity.rawValue
        notes = draft.normalizedNotes
        muscleGroupRaws = draft.kind == .strength ? draft.muscleGroups.map(\.rawValue) : []
        cardioTypeRaw = draft.kind == .cardio ? draft.cardioType?.rawValue : nil
        distanceKm = draft.kind == .cardio ? draft.distanceKm : nil
        updatedAt = now
    }

    var kind: ActivityKind {
        ActivityKind(rawValue: kindRaw) ?? .strength
    }

    var intensity: Intensity {
        Intensity(rawValue: intensityRaw) ?? .normal
    }

    var muscleGroups: [MuscleGroup] {
        muscleGroupRaws.compactMap(MuscleGroup.init(rawValue:))
    }

    var cardioType: CardioType? {
        cardioTypeRaw.flatMap(CardioType.init(rawValue:))
    }

    /// Atalho em português para chamadas legadas; a interface usa `summaryTitle(in:)`.
    var summaryTitle: String {
        summaryTitle(in: .ptBR)
    }

    func summaryTitle(in language: AppLanguage) -> String {
        ActivitySummary.title(
            kind: kind,
            muscleGroups: muscleGroups,
            cardioType: cardioType,
            in: language
        )
    }
}

// MARK: - ActivityLike

extension ActivityEntry: ActivityLike {
    var activityKind: ActivityKind { kind }
}
