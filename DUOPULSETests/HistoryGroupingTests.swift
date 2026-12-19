import XCTest
@testable import DUOPULSE

final class HistoryGroupingTests: XCTestCase {
    private struct Sample: ActivityLike {
        let activityKind: ActivityKind
        let performedAt: Date
    }

    private let utc = TimeZone(secondsFromGMT: 0)!

    private var utcRules: DateRules {
        DateRules(calendar: Calendar(identifier: .gregorian), timeZone: utc)
    }

    func testFilterMatchesKinds() {
        XCTAssertTrue(ActivityFilter.all.matches(.strength))
        XCTAssertTrue(ActivityFilter.all.matches(.cardio))
        XCTAssertTrue(ActivityFilter.strength.matches(.strength))
        XCTAssertFalse(ActivityFilter.strength.matches(.cardio))
        XCTAssertFalse(ActivityFilter.cardio.matches(.strength))
        XCTAssertTrue(ActivityFilter.cardio.matches(.cardio))
    }

    func testBucketsGroupByLocalDayAndSortNewestFirst() {
        let day6Morning = date(day: 6, month: 5, year: 2024, hour: 8, minute: 0, in: utc)
        let day6Night = date(day: 6, month: 5, year: 2024, hour: 21, minute: 0, in: utc)
        let day7 = date(day: 7, month: 5, year: 2024, hour: 18, minute: 0, in: utc)

        let entries = [
            Sample(activityKind: .strength, performedAt: day6Morning),
            Sample(activityKind: .cardio, performedAt: day7),
            Sample(activityKind: .strength, performedAt: day6Night)
        ]

        let buckets = utcRules.buckets(for: entries, filter: .all)

        XCTAssertEqual(buckets.count, 2)
        XCTAssertEqual(buckets.map(\.day), [utcRules.dayKey(for: day7), utcRules.dayKey(for: day6Morning)])
        XCTAssertEqual(buckets[0].entries.count, 1)
        XCTAssertEqual(buckets[1].entries.count, 2)
        XCTAssertEqual(buckets[1].entries.map(\.performedAt), [day6Night, day6Morning])
        XCTAssertFalse(buckets[0].isDoubleActivityDay)
        XCTAssertFalse(buckets[1].isDoubleActivityDay)
    }

    func testStrengthFilterShowsOnlyStrengthButKeepsDoubleBadgeFromRealDay() {
        let strength = date(day: 6, month: 5, year: 2024, hour: 8, minute: 0, in: utc)
        let cardio = date(day: 6, month: 5, year: 2024, hour: 20, minute: 0, in: utc)
        let entries = [
            Sample(activityKind: .strength, performedAt: strength),
            Sample(activityKind: .cardio, performedAt: cardio)
        ]

        let buckets = utcRules.buckets(for: entries, filter: .strength)

        XCTAssertEqual(buckets.count, 1)
        XCTAssertEqual(buckets[0].entries.count, 1)
        XCTAssertEqual(buckets[0].entries.first?.activityKind, .strength)
        XCTAssertTrue(
            buckets[0].isDoubleActivityDay,
            "O dia real tem força e cardio; o selo deve permanecer no filtro Força."
        )
    }

    func testCardioFilterShowsOnlyCardioButKeepsDoubleBadgeFromRealDay() {
        let strength = date(day: 6, month: 5, year: 2024, hour: 8, minute: 0, in: utc)
        let cardio = date(day: 6, month: 5, year: 2024, hour: 20, minute: 0, in: utc)
        let entries = [
            Sample(activityKind: .strength, performedAt: strength),
            Sample(activityKind: .cardio, performedAt: cardio)
        ]

        let buckets = utcRules.buckets(for: entries, filter: .cardio)

        XCTAssertEqual(buckets.count, 1)
        XCTAssertEqual(buckets[0].entries.count, 1)
        XCTAssertEqual(buckets[0].entries.first?.activityKind, .cardio)
        XCTAssertTrue(
            buckets[0].isDoubleActivityDay,
            "O dia real tem força e cardio; o selo deve permanecer no filtro Cardio."
        )
    }

    func testFilterWithoutMatchesReturnsNoBuckets() {
        let entries = [
            Sample(activityKind: .strength, performedAt: date(day: 6, month: 5, year: 2024, hour: 8, minute: 0, in: utc)),
            Sample(activityKind: .strength, performedAt: date(day: 7, month: 5, year: 2024, hour: 8, minute: 0, in: utc))
        ]

        XCTAssertTrue(utcRules.buckets(for: entries, filter: .cardio).isEmpty)
        XCTAssertEqual(utcRules.buckets(for: entries, filter: .strength).count, 2)
        XCTAssertEqual(utcRules.buckets(for: entries, filter: .all).count, 2)
    }

    func testInjectedTimeZonesGroupSameInstantsIntoDifferentLocalDays() {
        let plusTwo = TimeZone(secondsFromGMT: 7200)!
        let plusTwoRules = DateRules(calendar: Calendar(identifier: .gregorian), timeZone: plusTwo)

        // 06/05 23:30 UTC e 07/05 00:30 UTC: dias diferentes em UTC, mesmo dia em UTC+2.
        let late = date(day: 6, month: 5, year: 2024, hour: 23, minute: 30, in: utc)
        let early = date(day: 7, month: 5, year: 2024, hour: 0, minute: 30, in: utc)
        let entries = [
            Sample(activityKind: .strength, performedAt: late),
            Sample(activityKind: .cardio, performedAt: early)
        ]

        let utcBuckets = utcRules.buckets(for: entries, filter: .all)
        let plusTwoBuckets = plusTwoRules.buckets(for: entries, filter: .all)

        XCTAssertEqual(utcBuckets.count, 2)
        XCTAssertTrue(utcBuckets.allSatisfy { !$0.isDoubleActivityDay })

        XCTAssertEqual(plusTwoBuckets.count, 1)
        XCTAssertEqual(plusTwoBuckets[0].entries.count, 2)
        XCTAssertTrue(plusTwoBuckets[0].isDoubleActivityDay)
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
