import Foundation
import SwiftUI

/// Aparência selecionada em Ajustes: Sistema, Claro ou Escuro.
enum AppAppearance: String, CaseIterable, Identifiable, Equatable {
    case system
    case light
    case dark

    static let userDefaultsKey = "appAppearance"
    static let defaultValue: AppAppearance = .system

    var id: String { rawValue }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    func label(in language: AppLanguage) -> String {
        switch self {
        case .system: return language.text("settings.appearance.system")
        case .light: return language.text("settings.appearance.light")
        case .dark: return language.text("settings.appearance.dark")
        }
    }
}

/// Preferências locais do aplicativo. Lê e grava somente em `UserDefaults`.
/// Chaves: `appLanguage`, `appAppearance` e `weeklyGoal`.
final class PreferencesStore: ObservableObject {
    static let languageKey = AppLanguage.userDefaultsKey
    static let appearanceKey = AppAppearance.userDefaultsKey
    static let weeklyGoalKey = "weeklyGoal"
    static let defaultWeeklyGoal = 5
    static let weeklyGoalRange = 1...14

    @Published private(set) var language: AppLanguage
    @Published private(set) var appearance: AppAppearance
    @Published private(set) var weeklyGoal: Int

    private let defaults: UserDefaults
    private let preferredLanguages: [String]

    init(
        defaults: UserDefaults = .standard,
        preferredLanguages: [String] = Locale.preferredLanguages
    ) {
        self.defaults = defaults
        self.preferredLanguages = preferredLanguages

        let storedLanguage = defaults.string(forKey: Self.languageKey)
            .flatMap(AppLanguage.init(rawValue:))
        language = storedLanguage ?? .system

        let storedAppearance = defaults.string(forKey: Self.appearanceKey)
            .flatMap(AppAppearance.init(rawValue:))
        appearance = storedAppearance ?? AppAppearance.defaultValue

        if let storedGoal = defaults.object(forKey: Self.weeklyGoalKey) as? Int {
            weeklyGoal = Self.clampWeeklyGoal(storedGoal)
        } else {
            weeklyGoal = Self.defaultWeeklyGoal
        }
    }

    /// Idioma concreto aplicado à interface. Em `system`, resolve as preferências do dispositivo.
    var resolvedLanguage: AppLanguage {
        AppLanguage.resolved(from: language, preferredLanguages: preferredLanguages)
    }

    func selectLanguage(_ newLanguage: AppLanguage) {
        if language != newLanguage {
            language = newLanguage
        }
        defaults.set(newLanguage.rawValue, forKey: Self.languageKey)
    }

    func selectAppearance(_ newAppearance: AppAppearance) {
        if appearance != newAppearance {
            appearance = newAppearance
        }
        defaults.set(newAppearance.rawValue, forKey: Self.appearanceKey)
    }

    func setWeeklyGoal(_ value: Int) {
        let clamped = Self.clampWeeklyGoal(value)
        if weeklyGoal != clamped {
            weeklyGoal = clamped
        }
        defaults.set(clamped, forKey: Self.weeklyGoalKey)
    }

    static func clampWeeklyGoal(_ value: Int) -> Int {
        min(max(value, weeklyGoalRange.lowerBound), weeklyGoalRange.upperBound)
    }
}

/// Versão e nome lidos do bundle, exibidos em Ajustes > Sobre.
struct AppInfo: Equatable {
    let displayName: String
    let shortVersion: String
    let build: String

    static let current = AppInfo(bundle: .main)

    init(bundle: Bundle = .main) {
        let info = bundle.infoDictionary ?? [:]
        displayName = info["CFBundleDisplayName"] as? String
            ?? info["CFBundleName"] as? String
            ?? "DUOPULSE"
        shortVersion = info["CFBundleShortVersionString"] as? String ?? "1.0"
        build = info["CFBundleVersion"] as? String ?? "1"
    }

    var versionDisplay: String {
        "\(shortVersion) (\(build))"
    }
}
