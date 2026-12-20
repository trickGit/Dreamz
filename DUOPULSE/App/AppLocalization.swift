import Foundation
import SwiftUI

/// Idiomas oferecidos pela interface. `system` segue o primeiro idioma suportado
/// nas preferências do dispositivo; a escolha manual é salva em `UserDefaults`.
enum AppLanguage: String, CaseIterable, Identifiable, Equatable {
    case system
    case ptBR = "pt-BR"
    case en
    case ko

    static let userDefaultsKey = "appLanguage"
    static let fallback: AppLanguage = .en

    var id: String { rawValue }

    /// Código da pasta `.lproj` para os idiomas com recurso próprio.
    var resourceCode: String? {
        switch self {
        case .system: return nil
        case .ptBR: return "pt-BR"
        case .en: return "en"
        case .ko: return "ko"
        }
    }

    var locale: Locale {
        switch self {
        case .ptBR: return Locale(identifier: "pt_BR")
        case .en: return Locale(identifier: "en")
        case .ko: return Locale(identifier: "ko")
        case .system:
            return AppLanguage.resolvedSystem(preferredLanguages: Locale.preferredLanguages).locale
        }
    }

    /// Nome exibido na lista de idiomas. Os nomes são endônimos para permanecerem
    /// reconhecíveis mesmo quando a interface está em outro idioma.
    func displayName(in language: AppLanguage) -> String {
        switch self {
        case .system: return language.text("settings.language.system")
        case .ptBR: return "Português"
        case .en: return "English"
        case .ko: return "한국어"
        }
    }

    /// Resolve a seleção salva para um idioma concreto com recurso `.lproj`.
    static func resolved(from selection: AppLanguage, preferredLanguages: [String]) -> AppLanguage {
        switch selection {
        case .ptBR, .en, .ko:
            return selection
        case .system:
            return resolvedSystem(preferredLanguages: preferredLanguages)
        }
    }

    /// Usa o primeiro idioma preferido suportado. Sem correspondência, usa inglês.
    static func resolvedSystem(preferredLanguages: [String]) -> AppLanguage {
        for preferred in preferredLanguages {
            let normalized = preferred
                .lowercased()
                .replacingOccurrences(of: "_", with: "-")
            if normalized == "pt" || normalized.hasPrefix("pt-") { return .ptBR }
            if normalized == "en" || normalized.hasPrefix("en-") { return .en }
            if normalized == "ko" || normalized.hasPrefix("ko-") { return .ko }
        }
        return fallback
    }
}

extension AppLanguage {
    /// Bundle do idioma com fallback seguro para o bundle base.
    func bundle(in baseBundle: Bundle = .main) -> Bundle {
        let target: AppLanguage
        switch self {
        case .system:
            target = AppLanguage.resolvedSystem(preferredLanguages: Locale.preferredLanguages)
        case .ptBR, .en, .ko:
            target = self
        }

        guard let code = target.resourceCode,
              let path = baseBundle.path(forResource: code, ofType: "lproj"),
              let localized = Bundle(path: path) else {
            return baseBundle
        }
        return localized
    }

    /// Busca a chave no `Localizable.strings` do idioma; se faltar, devolve a própria chave.
    func text(_ key: String, in baseBundle: Bundle = .main) -> String {
        NSLocalizedString(key, tableName: nil, bundle: bundle(in: baseBundle), value: key, comment: "")
    }

    /// Interpolação localizada com o locale do idioma escolhido.
    func format(_ key: String, _ arguments: CVarArg...) -> String {
        String(format: text(key), locale: locale, arguments: arguments)
    }
}

// MARK: - Ambiente

private struct AppLanguageEnvironmentKey: EnvironmentKey {
    static let defaultValue = AppLanguage.resolvedSystem(preferredLanguages: Locale.preferredLanguages)
}

extension EnvironmentValues {
    /// Idioma já resolvido para exibição. A raiz injeta o valor e as telas o leem.
    var appLanguage: AppLanguage {
        get { self[AppLanguageEnvironmentKey.self] }
        set { self[AppLanguageEnvironmentKey.self] = newValue }
    }
}

// MARK: - Números e unidades

/// Formatação de números, durações e distância conforme o idioma escolhido.
/// A distância é sempre informada em quilômetros; milhas não fazem parte da V1.
enum AppFormatting {
    static func minutes(_ value: Int, in language: AppLanguage) -> String {
        language.format("format.duration", integer(value, in: language))
    }

    static func distanceKm(_ value: Double, in language: AppLanguage) -> String {
        let formatter = NumberFormatter()
        formatter.locale = language.locale
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 2
        formatter.minimumFractionDigits = 0
        let number = formatter.string(from: NSNumber(value: value)) ?? String(value)
        return language.format("format.distance", number)
    }

    static func weeklyGoal(_ value: Int, in language: AppLanguage) -> String {
        let key = value == 1 ? "format.weeklyGoal.one" : "format.weeklyGoal.other"
        return language.format(key, integer(value, in: language))
    }

    static func activityCount(_ value: Int, in language: AppLanguage) -> String {
        let key = value == 1 ? "format.activityCount.one" : "format.activityCount.other"
        return language.format(key, integer(value, in: language))
    }

    static func integer(_ value: Int, in language: AppLanguage) -> String {
        let formatter = NumberFormatter()
        formatter.locale = language.locale
        formatter.numberStyle = .decimal
        formatter.usesGroupingSeparator = false
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? String(value)
    }

    static func decimal(_ value: Double, maxFractionDigits: Int = 1, in language: AppLanguage) -> String {
        let formatter = NumberFormatter()
        formatter.locale = language.locale
        formatter.numberStyle = .decimal
        formatter.usesGroupingSeparator = false
        formatter.maximumFractionDigits = maxFractionDigits
        formatter.minimumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? String(value)
    }
}
