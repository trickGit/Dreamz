import SwiftData
import SwiftUI

struct HistoryView: View {
    @Query(sort: \ActivityEntry.performedAt, order: .reverse) private var entries: [ActivityEntry]

    @Environment(\.appLanguage) private var language

    @State private var filter: ActivityFilter = .all
    @State private var showingStrength = false
    @State private var showingCardio = false

    private let rules = DateRules()

    /// Agrupamento e selo de dia duplo vêm de regras puras e testáveis.
    /// O selo é calculado sobre todos os registros, então permanece com qualquer filtro.
    private var buckets: [ActivityDayBucket<ActivityEntry>] {
        rules.buckets(for: entries, filter: filter)
    }

    private var registerStrengthTitle: String {
        language.format("form.title.register", ActivityKind.strength.label(language))
    }

    private var registerCardioTitle: String {
        language.format("form.title.register", ActivityKind.cardio.label(language))
    }

    private var filterEmptyTitle: String {
        switch filter {
        case .all: return language.text("history.filterEmpty.all.title")
        case .strength: return language.text("history.filterEmpty.strength.title")
        case .cardio: return language.text("history.filterEmpty.cardio.title")
        }
    }

    private var filterEmptyMessage: String {
        switch filter {
        case .all:
            return language.text("history.filterEmpty.all.message")
        case .strength:
            return language.text("history.filterEmpty.strength.message")
        case .cardio:
            return language.text("history.filterEmpty.cardio.message")
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if entries.isEmpty {
                    emptyHistoryState
                } else {
                    historyList
                }
            }
            .background(DuoTheme.background.ignoresSafeArea())
            .navigationTitle(language.text("history.title"))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            showingStrength = true
                        } label: {
                            Label(
                                registerStrengthTitle,
                                systemImage: ActivityKind.strength.symbolName
                            )
                        }
                        Button {
                            showingCardio = true
                        } label: {
                            Label(
                                registerCardioTitle,
                                systemImage: ActivityKind.cardio.symbolName
                            )
                        }
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel(language.text("history.action.register"))
                }
            }
            .sheet(isPresented: $showingStrength) {
                ActivityFormView(mode: .create(.strength))
            }
            .sheet(isPresented: $showingCardio) {
                ActivityFormView(mode: .create(.cardio))
            }
        }
        .tint(DuoTheme.interactive)
    }

    private var historyList: some View {
        List {
            Section {
                Picker(language.text("history.filter.label"), selection: $filter) {
                    ForEach(ActivityFilter.allCases) { option in
                        Text(option.label(language)).tag(option)
                    }
                }
                .pickerStyle(.segmented)
                .tint(DuoTheme.primary)
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)

            if buckets.isEmpty {
                Section {
                    filterEmptyState
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            } else {
                ForEach(buckets) { bucket in
                    Section {
                        ForEach(bucket.entries) { entry in
                            NavigationLink {
                                ActivityDetailView(entry: entry)
                            } label: {
                                HistoryRow(entry: entry)
                            }
                            .listRowBackground(DuoTheme.surface)
                        }
                    } header: {
                        HStack(spacing: 8) {
                            Text(rules.dayTitle(for: bucket.day, locale: language.locale))
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(DuoTheme.ink)

                            if bucket.isDoubleActivityDay {
                                DoubleDayBadge()
                            }
                        }
                        .textCase(nil)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(DuoTheme.background)
    }

    private var emptyHistoryState: some View {
        ScrollView {
            VStack(spacing: 16) {
                DuoIconBadge(
                    symbol: "figure.walk",
                    tint: DuoTheme.interactive,
                    background: DuoTheme.surfaceMuted,
                    size: 64
                )

                Text(language.text("history.empty.title"))
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(DuoTheme.ink)

                Text(language.text("history.empty.message"))
                    .font(.subheadline)
                    .foregroundStyle(DuoTheme.secondaryInk)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 320)

                VStack(spacing: 10) {
                    Button(registerStrengthTitle) {
                        showingStrength = true
                    }
                    .buttonStyle(
                        DuoSoftButtonStyle(
                            tint: ActivityKind.strength.accentColor,
                            background: ActivityKind.strength.softColor
                        )
                    )

                    Button(registerCardioTitle) {
                        showingCardio = true
                    }
                    .buttonStyle(
                        DuoSoftButtonStyle(
                            tint: ActivityKind.cardio.accentColor,
                            background: ActivityKind.cardio.softColor
                        )
                    )
                }
                .frame(maxWidth: 300)
                .padding(.top, 4)
            }
            .frame(maxWidth: .infinity)
            .padding(24)
            .padding(.top, 40)
        }
    }

    /// Estado exibido quando há registros no histórico, mas nenhum atende ao filtro.
    /// Fica dentro da lista, abaixo do seletor, para o usuário nunca perder os filtros.
    private var filterEmptyState: some View {
        VStack(spacing: 12) {
            DuoIconBadge(
                symbol: "line.3.horizontal.decrease",
                tint: DuoTheme.interactive,
                background: DuoTheme.surfaceMuted,
                size: 54
            )

            Text(filterEmptyTitle)
                .font(.headline)
                .foregroundStyle(DuoTheme.ink)

            Text(filterEmptyMessage)
                .font(.subheadline)
                .foregroundStyle(DuoTheme.secondaryInk)
                .multilineTextAlignment(.center)

            if filter != .all {
                Button(language.text("history.action.showAll")) {
                    filter = .all
                }
                .buttonStyle(
                    DuoSoftButtonStyle(
                        tint: DuoTheme.interactive,
                        background: DuoTheme.surfaceMuted
                    )
                )
                .padding(.top, 2)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
    }
}

private struct HistoryRow: View {
    let entry: ActivityEntry

    @Environment(\.appLanguage) private var language

    private let rules = DateRules()

    private var details: String {
        "\(AppFormatting.minutes(entry.durationMinutes, in: language)) · \(entry.intensity.label(language))"
    }

    var body: some View {
        HStack(spacing: 12) {
            DuoIconBadge(
                symbol: entry.kind.symbolName,
                tint: entry.kind.accentColor,
                background: entry.kind.softColor,
                size: DuoTheme.minTouch
            )

            VStack(alignment: .leading, spacing: 3) {
                Text(entry.summaryTitle(in: language))
                    .font(.headline)
                    .foregroundStyle(DuoTheme.ink)
                Text(details)
                    .font(.caption)
                    .foregroundStyle(DuoTheme.secondaryInk)
            }

            Spacer(minLength: 8)

            Text(rules.timeTitle(for: entry.performedAt, locale: language.locale))
                .font(.caption.weight(.medium))
                .foregroundStyle(DuoTheme.secondaryInk)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}
