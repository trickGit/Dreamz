import SwiftData
import SwiftUI

struct HistoryView: View {
    @Query(sort: \ActivityEntry.performedAt, order: .reverse) private var entries: [ActivityEntry]

    @State private var filter: ActivityFilter = .all
    @State private var showingStrength = false
    @State private var showingCardio = false

    private let rules = DateRules()

    /// Agrupamento e selo de dia duplo vêm de regras puras e testáveis.
    /// O selo é calculado sobre todos os registros, então permanece com qualquer filtro.
    private var buckets: [ActivityDayBucket<ActivityEntry>] {
        rules.buckets(for: entries, filter: filter)
    }

    private var filterEmptyTitle: String {
        switch filter {
        case .all: return "Nenhuma atividade"
        case .strength: return "Nenhuma atividade de Força"
        case .cardio: return "Nenhuma atividade de Cardio"
        }
    }

    private var filterEmptyMessage: String {
        switch filter {
        case .all:
            return "Registre seu primeiro treino para começar o histórico."
        case .strength:
            return "Existem atividades no histórico, mas nenhuma de força. Ajuste o filtro ou registre um treino de força."
        case .cardio:
            return "Existem atividades no histórico, mas nenhuma de cardio. Ajuste o filtro ou registre uma atividade de cardio."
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
            .navigationTitle("Histórico")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            showingStrength = true
                        } label: {
                            Label("Registrar Força", systemImage: ActivityKind.strength.symbolName)
                        }
                        Button {
                            showingCardio = true
                        } label: {
                            Label("Registrar Cardio", systemImage: ActivityKind.cardio.symbolName)
                        }
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Registrar atividade")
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
                Picker("Filtro", selection: $filter) {
                    ForEach(ActivityFilter.allCases) { option in
                        Text(option.label).tag(option)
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
                            Text(rules.dayTitle(for: bucket.day))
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

                Text("Seu diário começa aqui")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(DuoTheme.ink)

                Text("Registre uma sessão de força ou cardio. O histórico guarda cada passo, sem cobrança.")
                    .font(.subheadline)
                    .foregroundStyle(DuoTheme.secondaryInk)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 320)

                VStack(spacing: 10) {
                    Button("Registrar Força") {
                        showingStrength = true
                    }
                    .buttonStyle(
                        DuoSoftButtonStyle(
                            tint: ActivityKind.strength.accentColor,
                            background: ActivityKind.strength.softColor
                        )
                    )

                    Button("Registrar Cardio") {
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
                Button("Mostrar todas") {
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

    private let rules = DateRules()

    var body: some View {
        HStack(spacing: 12) {
            DuoIconBadge(
                symbol: entry.kind.symbolName,
                tint: entry.kind.accentColor,
                background: entry.kind.softColor,
                size: DuoTheme.minTouch
            )

            VStack(alignment: .leading, spacing: 3) {
                Text(entry.summaryTitle)
                    .font(.headline)
                    .foregroundStyle(DuoTheme.ink)
                Text("\(entry.durationMinutes) min · \(entry.intensity.label)")
                    .font(.caption)
                    .foregroundStyle(DuoTheme.secondaryInk)
            }

            Spacer(minLength: 8)

            Text(rules.timeTitle(for: entry.performedAt))
                .font(.caption.weight(.medium))
                .foregroundStyle(DuoTheme.secondaryInk)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}
