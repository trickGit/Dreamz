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

    init(entry: ActivityEntry) {
        kind = entry.kind
        performedAt = entry.performedAt
        durationMinutes = entry.durationMinutes
        intensity = entry.intensity
        notes = entry.notes
        muscleGroups = entry.muscleGroups
        cardioType = entry.cardioType
        distanceKm = entry.distanceKm
    }

    /// Título localizado calculado na exibição, sem alterar os valores copiados.
    func summaryTitle(in language: AppLanguage) -> String {
        ActivitySummary.title(
            kind: kind,
            muscleGroups: muscleGroups,
            cardioType: cardioType,
            in: language
        )
    }

    /// Atalho em português para chamadas legadas.
    var summaryTitle: String {
        summaryTitle(in: .ptBR)
    }
}
