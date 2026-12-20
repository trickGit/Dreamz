import XCTest
@testable import DUOPULSE

final class AppLocalizationTests: XCTestCase {
    func testSystemSelectionUsesFirstSupportedPreferredLanguage() {
        XCTAssertEqual(AppLanguage.resolved(from: .system, preferredLanguages: ["pt-BR", "en-US"]), .ptBR)
        XCTAssertEqual(AppLanguage.resolved(from: .system, preferredLanguages: ["en-GB", "pt-BR"]), .en)
        XCTAssertEqual(AppLanguage.resolved(from: .system, preferredLanguages: ["ko-KR", "en-US"]), .ko)
        XCTAssertEqual(AppLanguage.resolved(from: .system, preferredLanguages: ["es-ES", "ko-KR"]), .ko)
        XCTAssertEqual(AppLanguage.resolved(from: .system, preferredLanguages: ["pt-PT"]), .ptBR)
    }

    func testSystemSelectionFallsBackToEnglishWhenUnsupported() {
        XCTAssertEqual(AppLanguage.resolved(from: .system, preferredLanguages: ["es-ES", "fr-FR"]), .en)
        XCTAssertEqual(AppLanguage.resolved(from: .system, preferredLanguages: []), .en)
    }

    func testManualSelectionOverridesPreferredLanguages() {
        XCTAssertEqual(AppLanguage.resolved(from: .ptBR, preferredLanguages: ["ko-KR"]), .ptBR)
        XCTAssertEqual(AppLanguage.resolved(from: .en, preferredLanguages: ["pt-BR"]), .en)
        XCTAssertEqual(AppLanguage.resolved(from: .ko, preferredLanguages: ["en-US"]), .ko)
    }

    func testLocalesUseExpectedIdentifiers() {
        XCTAssertEqual(AppLanguage.ptBR.locale.identifier, "pt_BR")
        XCTAssertEqual(AppLanguage.en.locale.identifier, "en")
        XCTAssertEqual(AppLanguage.ko.locale.identifier, "ko")
    }

    func testEachSupportedLanguageLoadsItsOwnLocalizableStrings() {
        XCTAssertEqual(AppLanguage.ptBR.text("activity.kind.strength"), "Força")
        XCTAssertEqual(AppLanguage.en.text("activity.kind.strength"), "Strength")
        XCTAssertEqual(AppLanguage.ko.text("activity.kind.strength"), "근력")

        XCTAssertEqual(AppLanguage.ptBR.text("validation.muscleRequired"), "Selecione ao menos um grupo muscular.")
        XCTAssertEqual(AppLanguage.en.text("validation.muscleRequired"), "Select at least one muscle group.")
        XCTAssertEqual(AppLanguage.ko.text("validation.muscleRequired"), "근육 부위를 하나 이상 선택해 주세요.")

        XCTAssertEqual(AppLanguage.ptBR.text("settings.title"), "Ajustes")
        XCTAssertEqual(AppLanguage.en.text("settings.title"), "Settings")
        XCTAssertEqual(AppLanguage.ko.text("settings.title"), "설정")
    }

    func testMissingKeyFallsBackToKey() {
        XCTAssertEqual(AppLanguage.en.text("missing.key"), "missing.key")
    }

    func testResourceBundlesExistForEachLanguage() throws {
        let base = Bundle.main
        for language in [AppLanguage.ptBR, .en, .ko] {
            let code = try XCTUnwrap(language.resourceCode)
            _ = try XCTUnwrap(base.path(forResource: code, ofType: "lproj"))
            let localized = language.bundle(in: base)
            XCTAssertNotEqual(localized.bundlePath, base.bundlePath)
            XCTAssertTrue(localized.bundlePath.contains("\(code).lproj"))
        }
    }

    func testFallbackWhenBaseBundleHasNoLocalizations() {
        let testBundle = Bundle(for: Self.self)
        let resolved = AppLanguage.ptBR.bundle(in: testBundle)
        XCTAssertEqual(resolved.bundlePath, testBundle.bundlePath)
        XCTAssertEqual(
            AppLanguage.ptBR.text("activity.kind.strength", in: testBundle),
            "activity.kind.strength"
        )
    }

    func testAllLanguageFilesHaveSameKeysAndNonEmptyValues() throws {
        let dictionaries = try ["pt-BR", "en", "ko"].map { try stringsDictionary(for: $0) }
        let expectedKeys = Set(dictionaries[0].keys)

        XCTAssertFalse(expectedKeys.isEmpty)
        for dictionary in dictionaries {
            XCTAssertEqual(Set(dictionary.keys), expectedKeys)
            XCTAssertTrue(dictionary.values.allSatisfy { !$0.isEmpty })
        }
    }

    func testLocalizedEnumLabels() {
        XCTAssertEqual(ActivityKind.strength.label(.ptBR), "Força")
        XCTAssertEqual(ActivityKind.strength.label(.en), "Strength")
        XCTAssertEqual(ActivityKind.cardio.label(.ko), "유산소")
        XCTAssertEqual(Intensity.intense.label(.en), "Intense")
        XCTAssertEqual(Intensity.intense.label(.ko), "강하게")
        XCTAssertEqual(MuscleGroup.shoulders.label(.en), "Shoulders")
        XCTAssertEqual(MuscleGroup.shoulders.label(.ko), "어깨")
        XCTAssertEqual(CardioType.running.label(.en), "Running")
        XCTAssertEqual(CardioType.running.label(.ko), "달리기")
        XCTAssertEqual(ActivityFilter.all.label(.en), "All")
        XCTAssertEqual(ActivityFilter.all.label(.ko), "전체")
    }

    func testFormattingUsesResolvedLanguageAndLocale() {
        XCTAssertEqual(AppFormatting.distanceKm(5.5, in: .ptBR), "5,5 km")
        XCTAssertEqual(AppFormatting.distanceKm(5.5, in: .en), "5.5 km")
        XCTAssertEqual(AppFormatting.distanceKm(5.5, in: .ko), "5.5 km")
        XCTAssertEqual(AppFormatting.distanceKm(5, in: .ptBR), "5 km")

        XCTAssertEqual(AppFormatting.minutes(30, in: .ptBR), "30 min")
        XCTAssertEqual(AppFormatting.minutes(30, in: .en), "30 min")
        XCTAssertEqual(AppFormatting.minutes(30, in: .ko), "30분")

        XCTAssertEqual(AppFormatting.weeklyGoal(1, in: .ptBR), "1 atividade")
        XCTAssertEqual(AppFormatting.weeklyGoal(5, in: .ptBR), "5 atividades")
        XCTAssertEqual(AppFormatting.weeklyGoal(1, in: .en), "1 activity")
        XCTAssertEqual(AppFormatting.weeklyGoal(5, in: .en), "5 activities")
        XCTAssertEqual(AppFormatting.weeklyGoal(14, in: .ko), "14개 활동")
    }

    func testDatesFollowSelectedLanguage() {
        let utc = TimeZone(secondsFromGMT: 0)!
        let rules = DateRules(
            calendar: Calendar(identifier: .gregorian),
            timeZone: utc
        )
        let date = makeDate(day: 6, month: 5, year: 2024, hour: 12, minute: 0, in: utc)

        XCTAssertTrue(rules.dayTitle(for: date, locale: AppLanguage.ptBR.locale).contains("mai"))
        XCTAssertTrue(rules.dayTitle(for: date, locale: AppLanguage.en.locale).contains("May"))
        let koreanDayTitle = rules.dayTitle(for: date, locale: AppLanguage.ko.locale)
        XCTAssertTrue(koreanDayTitle.contains("2024"))
        XCTAssertNotEqual(koreanDayTitle, rules.dayTitle(for: date, locale: AppLanguage.en.locale))

        XCTAssertTrue(rules.homeTitle(for: date, locale: AppLanguage.ptBR.locale).contains("segunda-feira"))
        XCTAssertTrue(rules.homeTitle(for: date, locale: AppLanguage.en.locale).contains("Monday"))
        XCTAssertTrue(rules.homeTitle(for: date, locale: AppLanguage.ko.locale).contains("월요일"))
    }

    private func stringsDictionary(for code: String) throws -> [String: String] {
        let url = Bundle.main.bundleURL
            .appendingPathComponent("\(code).lproj/Localizable.strings")
        let data = try Data(contentsOf: url)
        let propertyList = try PropertyListSerialization.propertyList(
            from: data,
            options: [],
            format: nil
        )
        return try XCTUnwrap(propertyList as? [String: String])
    }

    private func makeDate(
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
