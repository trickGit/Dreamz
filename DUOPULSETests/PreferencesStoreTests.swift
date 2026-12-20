import SwiftUI
import XCTest
@testable import DUOPULSE

final class PreferencesStoreTests: XCTestCase {
    private var suiteName: String!
    private var defaults: UserDefaults!

    override func setUp() {
        super.setUp()
        suiteName = "DUOPULSETests.PreferencesStore.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
        suiteName = nil
        super.tearDown()
    }

    func testDefaultsAreSystemSystemAndFive() {
        let store = PreferencesStore(defaults: defaults, preferredLanguages: ["en-US"])

        XCTAssertEqual(store.language, .system)
        XCTAssertEqual(store.appearance, .system)
        XCTAssertEqual(store.weeklyGoal, 5)
        XCTAssertNil(defaults.object(forKey: "appLanguage"))
        XCTAssertNil(defaults.object(forKey: "appAppearance"))
        XCTAssertNil(defaults.object(forKey: "weeklyGoal"))
    }

    func testSystemLanguageFollowsPreferredLanguages() {
        XCTAssertEqual(
            PreferencesStore(defaults: defaults, preferredLanguages: ["pt-BR", "en-US"]).resolvedLanguage,
            .ptBR
        )
        XCTAssertEqual(
            PreferencesStore(defaults: defaults, preferredLanguages: ["ko-KR"]).resolvedLanguage,
            .ko
        )
        XCTAssertEqual(
            PreferencesStore(defaults: defaults, preferredLanguages: ["es-ES"]).resolvedLanguage,
            .en
        )
    }

    func testSelectingLanguagePersistsRawValueAndResolvesImmediately() {
        let store = PreferencesStore(defaults: defaults, preferredLanguages: ["pt-BR"])

        store.selectLanguage(.ko)
        XCTAssertEqual(store.language, .ko)
        XCTAssertEqual(store.resolvedLanguage, .ko)
        XCTAssertEqual(defaults.string(forKey: "appLanguage"), "ko")

        let reloaded = PreferencesStore(defaults: defaults, preferredLanguages: ["pt-BR"])
        XCTAssertEqual(reloaded.language, .ko)
        XCTAssertEqual(reloaded.resolvedLanguage, .ko)

        reloaded.selectLanguage(.system)
        XCTAssertEqual(defaults.string(forKey: "appLanguage"), "system")
        XCTAssertEqual(reloaded.resolvedLanguage, .ptBR)

        reloaded.selectLanguage(.ptBR)
        XCTAssertEqual(defaults.string(forKey: "appLanguage"), "pt-BR")
        reloaded.selectLanguage(.en)
        XCTAssertEqual(defaults.string(forKey: "appLanguage"), "en")
    }

    func testSelectingAppearancePersistsRawValue() {
        let store = PreferencesStore(defaults: defaults, preferredLanguages: ["en-US"])

        store.selectAppearance(.dark)
        XCTAssertEqual(store.appearance, .dark)
        XCTAssertEqual(defaults.string(forKey: "appAppearance"), "dark")

        store.selectAppearance(.light)
        XCTAssertEqual(defaults.string(forKey: "appAppearance"), "light")

        let reloaded = PreferencesStore(defaults: defaults, preferredLanguages: ["en-US"])
        XCTAssertEqual(reloaded.appearance, .light)

        reloaded.selectAppearance(.system)
        XCTAssertEqual(defaults.string(forKey: "appAppearance"), "system")
    }

    func testAppearanceMapsToColorScheme() {
        XCTAssertNil(AppAppearance.system.colorScheme)
        XCTAssertEqual(AppAppearance.light.colorScheme, .light)
        XCTAssertEqual(AppAppearance.dark.colorScheme, .dark)
    }

    func testWeeklyGoalClampsToRangeAndPersists() {
        XCTAssertEqual(PreferencesStore.clampWeeklyGoal(0), 1)
        XCTAssertEqual(PreferencesStore.clampWeeklyGoal(-5), 1)
        XCTAssertEqual(PreferencesStore.clampWeeklyGoal(1), 1)
        XCTAssertEqual(PreferencesStore.clampWeeklyGoal(14), 14)
        XCTAssertEqual(PreferencesStore.clampWeeklyGoal(15), 14)
        XCTAssertEqual(PreferencesStore.clampWeeklyGoal(99), 14)

        let store = PreferencesStore(defaults: defaults, preferredLanguages: ["en-US"])
        store.setWeeklyGoal(1)
        XCTAssertEqual(store.weeklyGoal, 1)
        XCTAssertEqual(defaults.integer(forKey: "weeklyGoal"), 1)

        store.setWeeklyGoal(14)
        XCTAssertEqual(store.weeklyGoal, 14)
        XCTAssertEqual(defaults.integer(forKey: "weeklyGoal"), 14)

        store.setWeeklyGoal(0)
        XCTAssertEqual(store.weeklyGoal, 1)
        XCTAssertEqual(defaults.integer(forKey: "weeklyGoal"), 1)

        store.setWeeklyGoal(42)
        XCTAssertEqual(store.weeklyGoal, 14)
        XCTAssertEqual(defaults.integer(forKey: "weeklyGoal"), 14)

        let reloaded = PreferencesStore(defaults: defaults, preferredLanguages: ["en-US"])
        XCTAssertEqual(reloaded.weeklyGoal, 14)
    }

    func testStoredOutOfRangeGoalIsClampedOnLoad() {
        defaults.set(42, forKey: "weeklyGoal")
        XCTAssertEqual(
            PreferencesStore(defaults: defaults, preferredLanguages: ["en-US"]).weeklyGoal,
            14
        )

        defaults.set(-3, forKey: "weeklyGoal")
        XCTAssertEqual(
            PreferencesStore(defaults: defaults, preferredLanguages: ["en-US"]).weeklyGoal,
            1
        )
    }

    func testInvalidStoredValuesFallBackToDefaults() {
        defaults.set("fr", forKey: "appLanguage")
        defaults.set("neon", forKey: "appAppearance")
        defaults.set("not-a-number", forKey: "weeklyGoal")

        let store = PreferencesStore(defaults: defaults, preferredLanguages: ["en-US"])

        XCTAssertEqual(store.language, .system)
        XCTAssertEqual(store.appearance, .system)
        XCTAssertEqual(store.weeklyGoal, 5)
    }

    func testAppInfoReadsBundleVersion() {
        let info = AppInfo.current
        XCTAssertEqual(info.displayName, "DUOPULSE")
        XCTAssertEqual(info.shortVersion, "1.0")
        XCTAssertEqual(info.build, "1")
        XCTAssertEqual(info.versionDisplay, "1.0 (1)")
    }
}
