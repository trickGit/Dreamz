import XCTest
@testable import DUOPULSE

final class DateRulesTests: XCTestCase {
    private let utc = TimeZone(secondsFromGMT: 0)!

    func testWeekStartsOnMondayEvenWithEnglishLocale() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = utc
        calendar.locale = Locale(identifier: "en_US_POSIX")

        let rules = DateRules(calendar: calendar, timeZone: utc)
        let sunday = date(day: 12, month: 5, year: 2024, hour: 23, minute: 30, in: utc)
        let monday = date(day: 6, month: 5, year: 2024, hour: 0, minute: 0, in: utc)
        let nextMonday = date(day: 13, month: 5, year: 2024, hour: 0, minute: 0, in: utc)

        XCTAssertEqual(rules.startOfWeek(for: sunday), monday)
        XCTAssertEqual(rules.endOfWeek(for: sunday), nextMonday)
        XCTAssertTrue(rules.isInSameWeek(monday, sunday))
        XCTAssertFalse(rules.isInSameWeek(sunday, nextMonday))
    }

    func testLocalDayBoundaryUsesInjectedTimeZone() {
        let plusTwo = TimeZone(secondsFromGMT: 7200)!
        let utcRules = DateRules(calendar: Calendar(identifier: .gregorian), timeZone: utc)
        let plusTwoRules = DateRules(calendar: Calendar(identifier: .gregorian), timeZone: plusTwo)

        // 23:30 UTC e 00:30 UTC do dia seguinte: mesmo dia local em UTC+2.
        let late = date(day: 6, month: 5, year: 2024, hour: 23, minute: 30, in: utc)
        let early = date(day: 7, month: 5, year: 2024, hour: 0, minute: 30, in: utc)

        XCTAssertFalse(utcRules.isSameLocalDay(late, early))
        XCTAssertTrue(plusTwoRules.isSameLocalDay(late, early))
    }

    func testDoubleActivityDayIsClassificationOnly() {
        struct Sample: ActivityLike {
            let activityKind: ActivityKind
            let performedAt: Date
        }

        let rules = DateRules(calendar: Calendar(identifier: .gregorian), timeZone: utc)
        let strengthDate = date(day: 6, month: 5, year: 2024, hour: 8, minute: 0, in: utc)
        let cardioDate = date(day: 6, month: 5, year: 2024, hour: 22, minute: 45, in: utc)
        let otherDate = date(day: 7, month: 5, year: 2024, hour: 9, minute: 0, in: utc)

        let entries = [
            Sample(activityKind: .strength, performedAt: strengthDate),
            Sample(activityKind: .cardio, performedAt: cardioDate),
            Sample(activityKind: .strength, performedAt: otherDate)
        ]

        let doubleDays = rules.doubleActivityDayKeys(entries)

        XCTAssertEqual(doubleDays.count, 1)
        XCTAssertEqual(doubleDays.first, rules.dayKey(for: strengthDate))
        XCTAssertEqual(entries.count, 3, "Nenhuma atividade extra deve ser criada para o dia duplo.")
    }

    func testPastDateIsNotFuture() {
        let rules = DateRules(calendar: Calendar(identifier: .gregorian), timeZone: utc)
        let now = Date()

        XCTAssertFalse(rules.isFuture(now.addingTimeInterval(-86_400), now: now))
        XCTAssertTrue(rules.isFuture(now.addingTimeInterval(3_600), now: now))
    }

    private func date(
        day: Int,
        month: Int,
        year: Int,
        hour: Int,
        minute: Int,
        in timeZone: TimeZone
    ) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone

        var components = DateComponents()
        components.calendar = calendar
        components.timeZone = timeZone
        components.year = year
        components.month = month
        components.day = day
        components.hour = hour
        components.minute = minute

        return calendar.date(from: components)!
    }
}
