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
                    ContentUnavailableView {
                        Label("Nenhuma atividade", systemImage: "figure.walk")
                    } description: {
                        Text("Registre seu primeiro treino para começar o histórico.")
                    } actions: {
                        HStack(spacing: 12) {
                            Button("Registrar Força") { showingStrength = true }
                            Button("Registrar Cardio") { showingCardio = true }
                        }
                    }
                } else {
                    List {
                        Section {
                            Picker("Filtro", selection: $filter) {
                                ForEach(ActivityFilter.allCases) { option in
                                    Text(option.label).tag(option)
                                }
                            }
                            .pickerStyle(.segmented)
                        }

                        if buckets.isEmpty {
                            Section {
                                filterEmptyState
                            }
                        } else {
                            ForEach(buckets) { bucket in
                                Section {
                                    ForEach(bucket.entries) { entry in
                                        NavigationLink {
                                            ActivityDetailView(entry: entry)
                                        } label: {
                                            HistoryRow(entry: entry)
                                        }
                                    }
                                } header: {
                                    HStack(spacing: 8) {
                                        Text(rules.dayTitle(for: bucket.day))
                                        if bucket.isDoubleActivityDay {
                                            Text("Dia duplo")
                                                .font(.caption2.weight(.semibold))
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 2)
                                                .background(Color.accentColor.opacity(0.15))
                                                .clipShape(Capsule())
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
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
                }
            }
            .sheet(isPresented: $showingStrength) {
                ActivityFormView(mode: .create(.strength))
            }
            .sheet(isPresented: $showingCardio) {
                ActivityFormView(mode: .create(.cardio))
            }
        }
    }

    /// Estado exibido quando há registros no histórico, mas nenhum atende ao filtro.
    /// Fica dentro da lista, abaixo do seletor, para o usuário nunca perder os filtros.
    private var filterEmptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "line.3.horizontal.decrease.circle")
                .font(.largeTitle)
                .foregroundStyle(.secondary)

            Text(filterEmptyTitle)
                .font(.headline)

            Text(filterEmptyMessage)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            if filter != .all {
                Button("Mostrar todas") {
                    filter = .all
                }
                .buttonStyle(.bordered)
                .padding(.top, 2)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .listRowBackground(Color.clear)
    }
}

private struct HistoryRow: View {
    let entry: ActivityEntry

    private let rules = DateRules()

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: entry.kind.symbolName)
                .foregroundStyle(.tint)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 3) {
                Text(entry.summaryTitle)
                    .font(.headline)
                Text("\(entry.durationMinutes) min · \(entry.intensity.label)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text(rules.timeTitle(for: entry.performedAt))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}
