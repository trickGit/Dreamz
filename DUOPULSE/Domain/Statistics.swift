import Foundation

enum StatisticsPeriod: String, CaseIterable, Identifiable {
    case week
    case month

    var id: String { rawValue }

    func label(_ language: AppLanguage) -> String {
        language.text("stats.period.\(rawValue)")
    }
}

protocol StatisticsActivityLike {
    var performedAt: Date { get }
    var durationMinutes: Int { get }
    var distanceKm: Double? { get }
}

extension ActivityEntry: StatisticsActivityLike {}

struct StatisticsSummary: Equatable {
    let activityCount: Int
    let totalMinutes: Int
    let totalDistanceKm: Double

    static let empty = StatisticsSummary(activityCount: 0, totalMinutes: 0, totalDistanceKm: 0)
}

struct StatisticsBucket: Equatable, Identifiable {
    let start: Date
    let end: Date
    let count: Int

    var id: Date { start }
}

struct StatisticsRules {
    let calendar: Calendar

    init(calendar: Calendar = .current, timeZone: TimeZone = .current) {
        var resolved = calendar
        resolved.timeZone = timeZone
        resolved.firstWeekday = 2
        self.calendar = resolved
    }

    func interval(for period: StatisticsPeriod, containing date: Date) -> DateInterval {
        switch period {
        case .week:
            let start = startOfWeek(for: date)
            let end = calendar.date(byAdding: .day, value: 7, to: start) ?? start
            return DateInterval(start: start, end: end)
        case .month:
            return calendar.dateInterval(of: .month, for: date)
                ?? DateInterval(start: startOfDay(for: date), end: startOfDay(for: date))
        }
    }

    func startOfDay(for date: Date) -> Date { calendar.startOfDay(for: date) }

    func startOfWeek(for date: Date) -> Date {
        let day = startOfDay(for: date)
        let weekday = calendar.component(.weekday, from: day)
        let daysSinceMonday = (weekday + 5) % 7
        return calendar.date(byAdding: .day, value: -daysSinceMonday, to: day) ?? day
    }

    func summarize<T: StatisticsActivityLike>(_ entries: [T], in interval: DateInterval) -> StatisticsSummary {
        var count = 0
        var minutes = 0
        var distance = 0.0

        // DateInterval.contains(_:) is closed at both ends. Statistics periods
        // are adjacent, so use [start, end) to keep a boundary record in one
        // period and one chart bucket only.
        for entry in entries where entry.performedAt >= interval.start && entry.performedAt < interval.end {
            count += 1
            if entry.durationMinutes > 0 { minutes += entry.durationMinutes }
            if let value = entry.distanceKm, value.isFinite, value >= 0 { distance += value }
        }

        return StatisticsSummary(activityCount: count, totalMinutes: minutes, totalDistanceKm: distance)
    }

    func buckets<T: StatisticsActivityLike>(for period: StatisticsPeriod, containing date: Date, entries: [T]) -> [StatisticsBucket] {
        let overall = interval(for: period, containing: date)
        let step: Calendar.Component = period == .week ? .day : .weekOfYear
        var result: [StatisticsBucket] = []
        var cursor = overall.start

        while cursor < overall.end {
            let next = calendar.date(byAdding: step, value: 1, to: cursor) ?? overall.end
            let bucketEnd = min(next, overall.end)
            result.append(StatisticsBucket(
                start: cursor,
                end: bucketEnd,
                count: summarize(entries, in: DateInterval(start: cursor, end: bucketEnd)).activityCount
            ))
            guard bucketEnd > cursor else { break }
            cursor = bucketEnd
        }
        return result
    }

    func weeklyActivityCount<T: StatisticsActivityLike>(_ entries: [T], containing date: Date) -> Int {
        summarize(entries, in: interval(for: .week, containing: date)).activityCount
    }

    func periodTitle(_ period: StatisticsPeriod, containing date: Date, locale: Locale) -> String {
        let value = interval(for: period, containing: date).start
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.locale = locale
        formatter.timeZone = calendar.timeZone
        formatter.setLocalizedDateFormatFromTemplate(period == .week ? "MMMMd" : "MMMMyyyy")
        return formatter.string(from: value)
    }

    func bucketLabel(_ bucket: StatisticsBucket, period: StatisticsPeriod, locale: Locale) -> String {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.locale = locale
        formatter.timeZone = calendar.timeZone
        formatter.setLocalizedDateFormatFromTemplate(period == .week ? "EEE" : "dMMM")
        return formatter.string(from: bucket.start)
    }
}
