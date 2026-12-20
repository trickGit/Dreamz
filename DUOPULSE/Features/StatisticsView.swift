import Charts
import SwiftData
import SwiftUI

struct StatisticsView: View {
    @Query(sort: \ActivityEntry.performedAt, order: .forward) private var entries: [ActivityEntry]
    @Environment(\.appLanguage) private var language
    @EnvironmentObject private var preferences: PreferencesStore
    @State private var period: StatisticsPeriod = .week

    private let referenceDate = Date()

    private var rules: StatisticsRules { StatisticsRules() }
    private var summary: StatisticsSummary {
        rules.summarize(entries, in: rules.interval(for: period, containing: referenceDate))
    }
    private var buckets: [StatisticsBucket] {
        rules.buckets(for: period, containing: referenceDate, entries: entries)
    }
    private var weeklyCount: Int {
        rules.weeklyActivityCount(entries, containing: referenceDate)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Picker(language.text("stats.period.label"), selection: $period) {
                        ForEach(StatisticsPeriod.allCases) { value in
                            Text(value.label(language)).tag(value)
                        }
                    }
                    .pickerStyle(.segmented)
                    .accessibilityLabel(language.text("stats.period.label"))

                    Text(rules.periodTitle(period, containing: referenceDate, locale: language.locale))
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(DuoTheme.secondaryInk)

                    summaryCards
                    weeklyGoalCard

                    if summary.activityCount == 0 {
                        emptyState
                    } else {
                        activityChart
                    }
                }
                .padding(20)
            }
            .background(DuoTheme.background.ignoresSafeArea())
            .navigationTitle(language.text("stats.title"))
        }
        .tint(DuoTheme.interactive)
    }

    private var summaryCards: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            metricCard(
                title: language.text("stats.metric.activities"),
                value: AppFormatting.integer(summary.activityCount, in: language),
                symbol: "figure.run",
                tint: DuoTheme.interactive
            )
            metricCard(
                title: language.text("stats.metric.duration"),
                value: AppFormatting.minutes(summary.totalMinutes, in: language),
                symbol: "clock",
                tint: DuoTheme.strength
            )
            metricCard(
                title: language.text("stats.metric.distance"),
                value: AppFormatting.distanceKm(summary.totalDistanceKm, in: language),
                symbol: "point.topleft.down.to.point.bottomright.curvepath",
                tint: DuoTheme.cardio
            )
        }
    }

    private var weeklyGoalCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label(language.text("stats.goal.title"), systemImage: "target")
                    .font(.headline)
                    .foregroundStyle(DuoTheme.ink)
                Spacer()
                Text(AppFormatting.weeklyGoal(preferences.weeklyGoal, in: language))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(DuoTheme.secondaryInk)
            }

            ProgressView(value: min(Double(weeklyCount) / Double(max(preferences.weeklyGoal, 1)), 1))
                .tint(DuoTheme.interactive)
                .accessibilityValue(language.format(
                    "stats.goal.progress",
                    AppFormatting.integer(weeklyCount, in: language),
                    AppFormatting.integer(preferences.weeklyGoal, in: language)
                ))

            Text(language.format(
                weeklyCount >= preferences.weeklyGoal ? "stats.goal.reached" : "stats.goal.progress",
                AppFormatting.integer(weeklyCount, in: language),
                AppFormatting.integer(preferences.weeklyGoal, in: language)
            ))
                .font(.subheadline)
                .foregroundStyle(DuoTheme.secondaryInk)
        }
        .padding(DuoTheme.cardPadding)
        .background(DuoTheme.surface, in: RoundedRectangle(cornerRadius: DuoTheme.cardRadius, style: .continuous))
    }

    private var activityChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(period == .week ? language.text("stats.chart.week") : language.text("stats.chart.month"))
                .font(.headline)
                .foregroundStyle(DuoTheme.ink)

            Chart(buckets) { bucket in
                BarMark(
                    x: .value(language.text("stats.chart.axis"), rules.bucketLabel(bucket, period: period, locale: language.locale)),
                    y: .value(language.text("stats.metric.activities"), bucket.count)
                )
                .foregroundStyle(DuoTheme.interactive)
                .accessibilityLabel(rules.bucketLabel(bucket, period: period, locale: language.locale))
                .accessibilityValue(AppFormatting.activityCount(bucket.count, in: language))
            }
            .chartYAxis {
                AxisMarks(position: .leading, values: .automatic) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                    AxisValueLabel()
                }
            }
            .frame(height: 190)
            .accessibilityElement(children: .contain)
            .accessibilityLabel(language.text("stats.chart.accessibility"))
        }
        .padding(DuoTheme.cardPadding)
        .background(DuoTheme.surface, in: RoundedRectangle(cornerRadius: DuoTheme.cardRadius, style: .continuous))
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label(language.text("stats.empty.title"), systemImage: "chart.bar.xaxis")
        } description: {
            Text(language.text("stats.empty.message"))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(DuoTheme.surface, in: RoundedRectangle(cornerRadius: DuoTheme.cardRadius, style: .continuous))
    }

    private func metricCard(title: String, value: String, symbol: String, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: symbol)
                .font(.title3.weight(.semibold))
                .foregroundStyle(tint)
            Text(value)
                .font(.title3.weight(.bold))
                .foregroundStyle(DuoTheme.ink)
                .minimumScaleFactor(0.8)
            Text(title)
                .font(.caption)
                .foregroundStyle(DuoTheme.secondaryInk)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(DuoTheme.surface, in: RoundedRectangle(cornerRadius: DuoTheme.controlRadius, style: .continuous))
    }
}
