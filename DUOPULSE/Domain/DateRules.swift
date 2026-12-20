import Foundation

/// Regras de data puras, com calendário e fuso injetáveis.
/// A semana é sempre de segunda a domingo, independente do locale do aparelho.
struct DateRules {
    let calendar: Calendar
    let timeZone: TimeZone

    init(calendar: Calendar = .current, timeZone: TimeZone = .current) {
        var resolved = calendar
        resolved.timeZone = timeZone
        resolved.firstWeekday = 2 // 2 = segunda-feira
        self.calendar = resolved
        self.timeZone = timeZone
    }

    func startOfDay(for date: Date) -> Date {
        calendar.startOfDay(for: date)
    }

    func startOfWeek(for date: Date) -> Date {
        let day = startOfDay(for: date)
        let weekday = calendar.component(.weekday, from: day) // 1 = domingo
        let daysSinceMonday = (weekday + 5) % 7
        return calendar.date(byAdding: .day, value: -daysSinceMonday, to: day) ?? day
    }

    /// Fim da semana exclusivo: abre no domingo seguinte à meia-noite.
    func endOfWeek(for date: Date) -> Date {
        let start = startOfWeek(for: date)
        return calendar.date(byAdding: .day, value: 7, to: start) ?? start
    }

    func dayKey(for date: Date) -> Date {
        startOfDay(for: date)
    }

    func isSameLocalDay(_ lhs: Date, _ rhs: Date) -> Bool {
        dayKey(for: lhs) == dayKey(for: rhs)
    }

    func isInSameWeek(_ lhs: Date, _ rhs: Date) -> Bool {
        startOfWeek(for: lhs) == startOfWeek(for: rhs)
    }

    func isFuture(_ date: Date, now: Date = Date()) -> Bool {
        date > now
    }

    func dayTitle(for date: Date, locale: Locale = .current) -> String {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeZone = timeZone
        formatter.locale = locale
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }

    /// Título da data no Início, como “segunda-feira, 6 de maio”.
    func homeTitle(for date: Date, locale: Locale = .current) -> String {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeZone = timeZone
        formatter.locale = locale
        formatter.setLocalizedDateFormatFromTemplate("EEEEMMMMd")
        return formatter.string(from: date)
    }

    func timeTitle(for date: Date, locale: Locale = .current) -> String {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeZone = timeZone
        formatter.locale = locale
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    /// Datas locais que têm força e cardio no mesmo dia. É só uma classificação:
    /// nenhuma atividade extra é criada e a meta continua contando atividades.
    func doubleActivityDayKeys<T: ActivityLike>(_ entries: [T]) -> Set<Date> {
        var strengthDays: Set<Date> = []
        var cardioDays: Set<Date> = []

        for entry in entries {
            let key = dayKey(for: entry.performedAt)
            switch entry.activityKind {
            case .strength: strengthDays.insert(key)
            case .cardio: cardioDays.insert(key)
            }
        }

        return strengthDays.intersection(cardioDays)
    }
}

/// Interface mínima para classificar atividades sem acoplar o domínio ao SwiftData.
protocol ActivityLike {
    var activityKind: ActivityKind { get }
    var performedAt: Date { get }
}
