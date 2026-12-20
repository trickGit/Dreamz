import Foundation

enum ActivityFilter: String, CaseIterable, Identifiable {
    case all
    case strength
    case cardio

    var id: String { rawValue }

    var label: String { label(.ptBR) }

    func label(_ language: AppLanguage) -> String {
        switch self {
        case .all: return language.text("filter.all")
        case .strength: return language.text("activity.kind.strength")
        case .cardio: return language.text("activity.kind.cardio")
        }
    }

    func matches(_ kind: ActivityKind) -> Bool {
        switch self {
        case .all: return true
        case .strength: return kind == .strength
        case .cardio: return kind == .cardio
        }
    }
}

/// Um grupo de atividades de um mesmo dia local.
struct ActivityDayBucket<Entry: ActivityLike>: Identifiable {
    let day: Date
    let entries: [Entry]
    let isDoubleActivityDay: Bool

    var id: Date { day }
}

extension DateRules {
    /// Filtra e agrupa por dia local (mais recente primeiro, e dentro do dia mais recente primeiro).
    /// O selo de dia duplo é calculado sobre TODOS os registros recebidos, não sobre o
    /// resultado filtrado: é uma classificação do dia real, então continua valendo com
    /// os filtros Força ou Cardio.
    func buckets<T: ActivityLike>(
        for entries: [T],
        filter: ActivityFilter
    ) -> [ActivityDayBucket<T>] {
        let doubleDays = doubleActivityDayKeys(entries)
        let filtered = entries.filter { filter.matches($0.activityKind) }
        let grouped = Dictionary(grouping: filtered) { dayKey(for: $0.performedAt) }

        return grouped.map { day, dayEntries in
            ActivityDayBucket(
                day: day,
                entries: dayEntries.sorted { $0.performedAt > $1.performedAt },
                isDoubleActivityDay: doubleDays.contains(day)
            )
        }
        .sorted { $0.day > $1.day }
    }
}
