import SwiftUI

/// Ajustes locais: idioma, aparência, meta semanal, distância em km,
/// informações do app e aviso de armazenamento local.
struct SettingsView: View {
    @EnvironmentObject private var preferences: PreferencesStore
    @Environment(\.appLanguage) private var language

    private let appInfo: AppInfo

    init(appInfo: AppInfo = .current) {
        self.appInfo = appInfo
    }

    private var languageSelection: Binding<AppLanguage> {
        Binding(
            get: { preferences.language },
            set: { preferences.selectLanguage($0) }
        )
    }

    private var appearanceSelection: Binding<AppAppearance> {
        Binding(
            get: { preferences.appearance },
            set: { preferences.selectAppearance($0) }
        )
    }

    private var weeklyGoalSelection: Binding<Int> {
        Binding(
            get: { preferences.weeklyGoal },
            set: { preferences.setWeeklyGoal($0) }
        )
    }

    var body: some View {
        NavigationStack {
            Form {
                languageSection
                appearanceSection
                weeklyGoalSection
                distanceSection
                aboutSection
                localStorageSection
            }
            .scrollContentBackground(.hidden)
            .background(DuoTheme.background.ignoresSafeArea())
            .navigationTitle(language.text("settings.title"))
            .tint(DuoTheme.interactive)
        }
    }

    private var languageSection: some View {
        Section {
            Picker(language.text("settings.language.title"), selection: languageSelection) {
                ForEach(AppLanguage.allCases) { option in
                    Text(option.displayName(in: language)).tag(option)
                }
            }
            .pickerStyle(.navigationLink)
        } header: {
            sectionHeader(language.text("settings.language.title"))
        } footer: {
            footer(language.text("settings.language.footer"))
        }
        .listRowBackground(DuoTheme.surface)
    }

    private var appearanceSection: some View {
        Section {
            Picker(language.text("settings.appearance.title"), selection: appearanceSelection) {
                ForEach(AppAppearance.allCases) { option in
                    Text(option.label(in: language)).tag(option)
                }
            }
            .pickerStyle(.segmented)
            .tint(DuoTheme.primary)
            .labelsHidden()
        } header: {
            sectionHeader(language.text("settings.appearance.title"))
        } footer: {
            footer(language.text("settings.appearance.footer"))
        }
        .listRowBackground(DuoTheme.surface)
    }

    private var weeklyGoalSection: some View {
        Section {
            Stepper(value: weeklyGoalSelection, in: PreferencesStore.weeklyGoalRange) {
                Text(AppFormatting.weeklyGoal(preferences.weeklyGoal, in: language))
                    .font(.body.weight(.medium))
                    .foregroundStyle(DuoTheme.ink)
                    .monospacedDigit()
            }
            .accessibilityLabel(language.text("settings.goal.title"))
            .accessibilityValue(AppFormatting.weeklyGoal(preferences.weeklyGoal, in: language))
        } header: {
            sectionHeader(language.text("settings.goal.title"))
        } footer: {
            footer(language.text("settings.goal.footer"))
        }
        .listRowBackground(DuoTheme.surface)
    }

    private var distanceSection: some View {
        Section {
            LabeledContent(
                language.text("settings.distance.unitTitle"),
                value: language.text("settings.distance.value")
            )
        } header: {
            sectionHeader(language.text("settings.distance.title"))
        } footer: {
            footer(language.text("settings.distance.footer"))
        }
        .listRowBackground(DuoTheme.surface)
    }

    private var aboutSection: some View {
        Section {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 12) {
                    DuoIconBadge(
                        symbol: "figure.mind.and.body",
                        tint: DuoTheme.onPrimary,
                        background: DuoTheme.primary,
                        size: 48
                    )
                    VStack(alignment: .leading, spacing: 2) {
                        Text(appInfo.displayName)
                            .font(.headline)
                            .foregroundStyle(DuoTheme.ink)
                        Text(language.text("settings.about.tagline"))
                            .font(.subheadline)
                            .foregroundStyle(DuoTheme.secondaryInk)
                    }
                }
                Text(language.text("settings.about.description"))
                    .font(.subheadline)
                    .foregroundStyle(DuoTheme.secondaryInk)
                    .fixedSize(horizontal: false, vertical: true)
                LabeledContent(
                    language.text("settings.about.versionTitle"),
                    value: appInfo.versionDisplay
                )
            }
            .padding(.vertical, 4)
        } header: {
            sectionHeader(language.text("settings.section.about"))
        }
        .listRowBackground(DuoTheme.surface)
    }

    private var localStorageSection: some View {
        Section {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "lock.iphone")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(DuoTheme.interactive)
                    .frame(width: 26)
                    .accessibilityHidden(true)
                Text(language.text("settings.storage.notice"))
                    .font(.footnote)
                    .foregroundStyle(DuoTheme.secondaryInk)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, 2)
        } header: {
            sectionHeader(language.text("settings.section.localStorage"))
        }
        .listRowBackground(DuoTheme.surface)
    }

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(DuoTheme.ink)
            .textCase(nil)
    }

    private func footer(_ message: String) -> some View {
        Text(message)
            .font(.footnote)
            .foregroundStyle(DuoTheme.secondaryInk)
            .textCase(nil)
    }
}
