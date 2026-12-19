import Foundation

/// Cópia em valores dos dados exibidos no detalhe de uma atividade.
/// A tela usa esta cópia para renderizar, então continua segura mesmo depois de o
/// modelo ser removido do contexto do SwiftData durante a exclusão.
struct ActivityEntrySnapshot: Equatable {
    let kind: ActivityKind
    let performedAt: Date
    let durationMinutes: Int
    let intensity: Intensity
    let notes: String?
    let muscleGroups: [MuscleGroup]
    let cardioType: CardioType?
    let distanceKm: Double?
    let summaryTitle: String

    init(entry: ActivityEntry) {
        kind = entry.kind
        performedAt = entry.performedAt
        durationMinutes = entry.durationMinutes
        intensity = entry.intensity
        notes = entry.notes
        muscleGroups = entry.muscleGroups
        cardioType = entry.cardioType
        distanceKm = entry.distanceKm
        summaryTitle = entry.summaryTitle
    }
}
