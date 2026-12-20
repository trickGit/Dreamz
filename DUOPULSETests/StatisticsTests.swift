import XCTest
@testable import DUOPULSE

final class StatisticsTests: XCTestCase {
    private struct Sample: StatisticsActivityLike {
        let performedAt: Date
        let durationMinutes: Int
        let distanceKm: Double?
    }

    private let timeZone = TimeZone(secondsFromGMT: 0)!

    func testWeekIsMondayThroughSundayAndSummarizesOptionalFields() {
        let rules = makeRules()
        let monday = makeDate(day: 6, month: 5, year: 2024)
        let sunday = makeDate(day: 12, month: 5, year: 2024, hour: 23, minute: 59)
        let nextMonday = makeDate(day: 13, month: 5, year: 2024)
        let entries = [
            Sample(performedAt: monday, durationMinutes: 30, distanceKm: 5.5),
            Sample(performedAt: sunday, durationMinutes: 0, distanceKm: nil),
            Sample(performedAt: nextMonday, durationMinutes: 60, distanceKm: 10)
        ]

        let result = rules.summarize(entries, in: rules.interval(for: .week, containing: monday))
        XCTAssertEqual(result.activityCount, 2)
        XCTAssertEqual(result.totalMinutes, 30)
        XCTAssertEqual(result.totalDistanceKm, 5.5, accuracy: 0.001)
    }

    func testInvalidDistanceIsIgnoredButActivityStillCounts() {
        let rules = makeRules()
        let date = makeDate(day: 8, month: 5, year: 2024)
        let entries = [
            Sample(performedAt: date, durationMinutes: -5, distanceKm: -2),
            Sample(performedAt: date, durationMinutes: 20, distanceKm: .infinity),
            Sample(performedAt: date, durationMinutes: 10, distanceKm: 2.25)
        ]

        let result = rules.summarize(entries, in: rules.interval(for: .week, containing: date))
        XCTAssertEqual(result.activityCount, 3)
        XCTAssertEqual(result.totalMinutes, 30)
        XCTAssertEqual(result.totalDistanceKm, 2.25, accuracy: 0.001)
    }

    func testBoundaryMidnightBelongsToOnlyTheFollowingPeriod() {
        let rules = makeRules()
        let monday = makeDate(day: 6, month: 5, year: 2024)
        let nextMonday = makeDate(day: 13, month: 5, year: 2024)
        let entry = Sample(performedAt: nextMonday, durationMinutes: 30, distanceKm: 3)

        let previousWeek = rules.interval(for: .week, containing: monday)
        let followingWeek = rules.interval(for: .week, containing: nextMonday)
        XCTAssertEqual(rules.summarize([entry], in: previousWeek), .empty)
        XCTAssertEqual(rules.summarize([entry], in: followingWeek).activityCount, 1)

        let may = rules.interval(for: .month, containing: makeDate(day: 15, month: 5, year: 2024))
        let juneStart = makeDate(day: 1, month: 6, year: 2024)
        let juneEntry = Sample(performedAt: juneStart, durationMinutes: 20, distanceKm: nil)
        XCTAssertEqual(rules.summarize([juneEntry], in: may), .empty)
    }

    func testWeekChartHasSevenLocalDayBuckets() {
        let rules = makeRules()
        let monday = makeDate(day: 6, month: 5, year: 2024)
        let entries = [
            Sample(performedAt: monday, durationMinutes: 20, distanceKm: nil),
            Sample(performedAt: makeDate(day: 8, month: 5, year: 2024), durationMinutes: 20, distanceKm: nil)
        ]

        let buckets = rules.buckets(for: .week, containing: monday, entries: entries)
        XCTAssertEqual(buckets.count, 7)
        XCTAssertEqual(buckets.map(\.count), [1, 0, 1, 0, 0, 0, 0])
    }

    func testDayBoundaryIsNotDuplicatedAcrossChartBuckets() {
        let rules = makeRules()
        let monday = makeDate(day: 6, month: 5, year: 2024)
        let nextDay = makeDate(day: 7, month: 5, year: 2024)
        let entries = [Sample(performedAt: nextDay, durationMinutes: 20, distanceKm: nil)]

        let buckets = rules.buckets(for: .week, containing: monday, entries: entries)
        XCTAssertEqual(buckets.reduce(0) { $0 + $1.count }, 1)
        XCTAssertEqual(buckets.map(\.count), [0, 1, 0, 0, 0, 0, 0])
    }

    func testMonthChartBucketsOnlyCoverSelectedMonth() {
        let rules = makeRules()
        let date = makeDate(day: 15, month: 5, year: 2024)
        let entries = [
            Sample(performedAt: makeDate(day: 30, month: 4, year: 2024), durationMinutes: 10, distanceKm: nil),
            Sample(performedAt: makeDate(day: 1, month: 5, year: 2024), durationMinutes: 10, distanceKm: nil),
            Sample(performedAt: makeDate(day: 31, month: 5, year: 2024), durationMinutes: 10, distanceKm: nil),
            Sample(performedAt: makeDate(day: 1, month: 6, year: 2024), durationMinutes: 10, distanceKm: nil)
        ]

        let buckets = rules.buckets(for: .month, containing: date, entries: entries)
        XCTAssertTrue((4...6).contains(buckets.count))
        XCTAssertEqual(buckets.reduce(0) { $0 + $1.count }, 2)
    }

    func testEmptyStatisticsStayZeroAndNeverDivideByZero() {
        let rules = makeRules()
        let date = makeDate(day: 15, month: 5, year: 2024)
        let summary = rules.summarize([Sample](), in: rules.interval(for: .month, containing: date))
        XCTAssertEqual(summary, .empty)
        XCTAssertEqual(rules.buckets(for: .month, containing: date, entries: [Sample]()).reduce(0) { $0 + $1.count }, 0)
    }

    private func makeRules() -> StatisticsRules {
        StatisticsRules(calendar: Calendar(identifier: .gregorian), timeZone: timeZone)
    }

    private func makeDate(day: Int, month: Int, year: Int, hour: Int = 12, minute: Int = 0) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        return calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
    }
}
