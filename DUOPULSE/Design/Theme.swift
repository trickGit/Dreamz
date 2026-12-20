import SwiftUI
import UIKit

/// Tokens visuais compartilhados. As cores mudam com o tema do sistema e os
/// acentos pastéis sempre aparecem acompanhados de texto ou símbolo.
enum DuoTheme {
    static let background = adaptive(light: 0xF8F5EF, dark: 0x111318)
    static let surface = adaptive(light: 0xFFFFFF, dark: 0x22252D)
    static let surfaceMuted = adaptive(light: 0xF1ECE2, dark: 0x2C303A)
    static let ink = adaptive(light: 0x15171C, dark: 0xF7F4EC)
    static let secondaryInk = adaptive(light: 0x5C616C, dark: 0xB8BDC8)
    static let separator = adaptive(light: 0xE6DFD2, dark: 0x343A46)

    /// Verde-limão reservado à ação principal e a pequenos marcos.
    static let primary = Color(red: 0.851, green: 0.953, blue: 0.420)
    static let onPrimary = Color(red: 0.067, green: 0.075, blue: 0.094)

    /// Força: lavanda. Cardio: azul. Dia duplo: pêssego.
    static let strength = adaptive(light: 0x6B52B3, dark: 0xC9B8F5)
    static let strengthSoft = adaptive(light: 0xEEE8FB, dark: 0x372F4D)
    static let cardio = adaptive(light: 0x22617A, dark: 0x8ECDF2)
    static let cardioSoft = adaptive(light: 0xE3F2F8, dark: 0x223A47)
    static let doubleDay = adaptive(light: 0x924A2E, dark: 0xFFBEA8)
    static let doubleDaySoft = adaptive(light: 0xFBE9E1, dark: 0x48332B)

    /// Tinta de controles nativos: legível nos dois temas.
    static let interactive = adaptive(light: 0x526400, dark: 0xD9F36B)

    /// Seletor segmentado: lima como fundo da opção ativa e texto carvão.
    /// O texto claro padrão do modo escuro ficaria ilegível sobre o lima.
    static func configureAppearance() {
        let control = UISegmentedControl.appearance()
        control.selectedSegmentTintColor = UIColor(
            red: 0.851,
            green: 0.953,
            blue: 0.420,
            alpha: 1
        )
        let selectedText: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor(
                red: 0.067,
                green: 0.075,
                blue: 0.094,
                alpha: 1
            )
        ]
        control.setTitleTextAttributes(selectedText, for: .selected)
        control.setTitleTextAttributes(selectedText, for: [.selected, .highlighted])
    }

    static let cardRadius: CGFloat = 22
    static let controlRadius: CGFloat = 14
    static let cardPadding: CGFloat = 20
    static let minTouch: CGFloat = 44
}

extension ActivityKind {
    var accentColor: Color {
        switch self {
        case .strength: return DuoTheme.strength
        case .cardio: return DuoTheme.cardio
        }
    }

    var softColor: Color {
        switch self {
        case .strength: return DuoTheme.strengthSoft
        case .cardio: return DuoTheme.cardioSoft
        }
    }
}

struct DuoIconBadge: View {
    let symbol: String
    let tint: Color
    let background: Color
    var size: CGFloat = DuoTheme.minTouch

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: size * 0.4, weight: .semibold))
            .foregroundStyle(tint)
            .frame(width: size, height: size)
            .background(
                background,
                in: RoundedRectangle(cornerRadius: size * 0.32, style: .continuous)
            )
            .accessibilityHidden(true)
    }
}

struct DoubleDayBadge: View {
    @Environment(\.appLanguage) private var language

    var body: some View {
        Label(language.text("badge.doubleDay"), systemImage: "circle.grid.2x2.fill")
            .font(.caption2.weight(.semibold))
            .foregroundStyle(DuoTheme.doubleDay)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(DuoTheme.doubleDaySoft, in: Capsule())
            .accessibilityLabel(language.text("badge.doubleDay.accessibility"))
    }
}

struct OptionalBadge: View {
    @Environment(\.appLanguage) private var language

    var body: some View {
        Text(language.text("common.optional"))
            .font(.caption2.weight(.medium))
            .foregroundStyle(DuoTheme.secondaryInk)
            .textCase(nil)
            .padding(.horizontal, 7)
            .padding(.vertical, 2)
            .background(DuoTheme.surfaceMuted, in: Capsule())
    }
}

struct DuoSoftButtonStyle: ButtonStyle {
    let tint: Color
    let background: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(tint)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: DuoTheme.minTouch)
            .background(background.opacity(configuration.isPressed ? 0.72 : 1))
            .clipShape(Capsule())
            .contentShape(Capsule())
    }
}

private func adaptive(light: UInt32, dark: UInt32) -> Color {
    Color(uiColor: UIColor { traits in
        let hex = traits.userInterfaceStyle == .dark ? dark : light
        return UIColor(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    })
}
