//
//  StudyDashboardView.swift
//  EnglishHelper — Presentation
//
//  The Study tab: a learning dashboard. Practice (due today, new in the set, cards never studied, Start —
//  free: flashcards are on the device), the Caught and In-flashcards lists (pushed), answers per day for the last week, and how the
//  cards are distributed by stage. Charts follow the dataviz rules: the reviews bars are one series
//  (one tone, today emphasised); the stages use the validated `Tokens.Chart.stage` set — not yet
//  learned in grey, learned (mature: an interval of 21+ days) in green — with a legend, counts and
//  "N of M learned", so nothing is told by colour alone; VoiceOver reads the numbers.
//  FIXED LAYOUT: every block keeps its size whatever the state — the progress line and the status
//  line are always there (an empty status keeps its room), every caption is one line (shrinking to
//  fit, never wrapping), and the stage legend is always the 2 × 2 grid. Only Dynamic Type resizes.
//

import SwiftUI
import Domain
import DesignSystem

public struct StudyDashboardView: View {
    @State private var model: StudyDashboardViewModel
    @State private var caught: StudyListViewModel
    @State private var studying: StudyListViewModel
    /// The list pushed from here. RootView owns it: it is part of the screen the app reopens on.
    @Binding private var list: LastScreen.StudyList?
    @Environment(AppUIState.self) private var ui
    @Environment(SubscriptionState.self) private var subscription

    public init(model: StudyDashboardViewModel, caught: StudyListViewModel, studying: StudyListViewModel,
                list: Binding<LastScreen.StudyList?>) {
        self.model = model
        self.caught = caught
        self.studying = studying
        self._list = list
    }

    public var body: some View {
        NavigationStack {
            ZStack {
                ScreenBackground()
                if let stats = model.stats {
                    let hasCharts = stats.inStudy > 0
                        || stats.distribution.total > 0
                        || stats.reviewsByDay.contains(where: { $0.count > 0 })
                    GeometryReader { geometry in
                        let topPad = Tokens.Space.s8
                        let bottomPad = Tokens.Space.s12
                        VerticalScrollView {
                            StudyDashboardStack(
                                spacing: Tokens.Space.s8,
                                targetHeight: max(0, geometry.size.height - topPad - bottomPad)
                            ) {
                                practiceCard(stats)
                                    .dashboardFlexWeight(hasCharts ? 0.3 : 0, maxExtra: 16)
                                listRow(icon: "tray", title: Loc.t("Пойманные", "Caught"),
                                        subtitle: Loc.t("Сохранённые и распознанные фразы", "Saved and caught phrases"),
                                        count: stats.caught, id: "study.caught") { list = .caught }
                                listRow(icon: "rectangle.stack", title: Loc.t("Во флеш-картах", "In flashcards"),
                                        subtitle: Loc.t("Фразы, которые вы учите", "The phrases you're learning"),
                                        count: stats.inStudy, id: "study.studying") { list = .studying }
                                if hasCharts {
                                    ReviewsCard(days: stats.reviewsByDay)
                                        .dashboardFlexWeight(1.4, maxExtra: 52)
                                    DistributionCard(distribution: stats.distribution)
                                        .dashboardFlexWeight(1.0, maxExtra: 36)
                                }
                            }
                            .padding(.horizontal, Tokens.Space.s16)
                            .padding(.top, topPad)
                            .padding(.bottom, bottomPad)
                            // A sideways swipe over a button must not press it (Study has no tab to its left).
                            .environment(\.swipeSafeButtons, true)
                        }
                        .scrollBounceBehavior(.basedOnSize)
                    }
                } else {
                    LoadingView(Loc.t("Загружаю…", "Loading…"))
                }
            }
            .clearGlassTabBar()
            .navigationTitle(Loc.t("Изучаю", "Study"))
            .settingsTrigger()
            .navigationDestination(isPresented: shows(.caught)) { StudyListView(model: caught) }
            .navigationDestination(isPresented: shows(.studying)) { StudyListView(model: studying) }
            // Every return here (launch, tab switch, back from a list, a closed session) re-counts. A new
            // day under the running app is RootView's (`onDayMayHaveChanged`): `onAppear` doesn't run
            // when the app comes back from the background.
            .onAppear { Task { await model.load() } }
            // The goal is set in Settings (a sheet over this screen): re-count when it closes.
            .onChange(of: ui.showSettings) { _, shown in if !shown { Task { await model.load() } } }
            .fullScreenCover(item: $model.session, onDismiss: { model.endPractice() }) { session in
                FlashcardSessionView(model: session) { model.session = nil }
                    .environment(subscription)   // its paywall (the wand's limit) is presented from the cover
            }
        }
    }

    // MARK: Practice

    private func practiceCard(_ stats: StudyStats) -> some View {
        let plan = stats.today
        return VStack(alignment: .leading, spacing: Tokens.Space.s12) {
            HStack(alignment: .firstTextBaseline) {
                Text(Loc.t("Флеш-карты", "Flashcards"))
                    .textStyle(Tokens.Text.headline)
                    .foregroundStyle(Tokens.Content.primary)
                Spacer()
                Text(Loc.t("Цель: \(plan.goal) в день", "Goal: \(plan.goal) a day", "Objectif : \(plan.goal) par jour",
                           "Objetivo: \(plan.goal) al día", "Ziel: \(plan.goal) pro Tag", "Obiettivo: \(plan.goal) al giorno"))
                    .textStyle(Tokens.Text.footnote)
                    .foregroundStyle(Tokens.Content.secondary)
            }
            GoalProgress(plan: plan)
            HStack(alignment: .top, spacing: Tokens.Space.s8) {
                StatTile(value: plan.due, label: Loc.t("к повторению", "to review"), id: "flashcards.due")
                StatTile(value: plan.nextSet.new, label: Loc.t("новых в наборе", "new in the set"),
                         id: "flashcards.newInSet")
                // Not "phrases in flashcards" — the In-flashcards row below already says that (GST-17).
                StatTile(value: stats.notStarted, label: Loc.t("ещё не изучались", "not studied yet"),
                         id: "flashcards.notStarted")
            }
            .frame(maxWidth: .infinity, alignment: .center)
            // Always one line, even with nothing to say — the card never changes height.
            let status = practiceStatus(stats)
            Spacer(minLength: 0)
            Text(status ?? " ")
                .textStyle(Tokens.Text.subhead)
                .foregroundStyle(Tokens.Content.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .accessibilityHidden(status == nil)
            if stats.inStudy == 0 {
                EHButton(Loc.t("Открыть «Пойманные»", "Open Caught"), icon: "tray", kind: .tonal,
                         fillWidth: true, accessibilityID: "flashcards.openCaught") { list = .caught }
            } else {
                // The day is one practice: Start, then Continue after a pause; past the goal, more.
                let more = plan.goalReached && plan.pending.total == 0
                EHButton(more ? Loc.t("Ещё \(plan.moreSize)", "\(plan.moreSize) more", "\(plan.moreSize) de plus",
                                      "\(plan.moreSize) más", "\(plan.moreSize) weitere", "Altre \(plan.moreSize)")
                              : plan.studied > 0 ? Loc.t("Продолжить", "Continue") : Loc.t("Начать", "Start"),
                         kind: .primary, fillWidth: true, accessibilityID: "flashcards.start") {
                    model.startPractice(extra: more)
                }
                .disabled(!plan.hasMore)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .padding(Tokens.Space.s16)
        .glassPanel(cornerRadius: Tokens.Radius.card)
    }

    private func practiceStatus(_ stats: StudyStats) -> String? {
        let plan = stats.today
        if stats.inStudy == 0, model.preparingStarter {
            return Loc.t("Подбираем первые карточки…", "Picking your first cards…", "Choix de vos premières cartes…",
                         "Eligiendo tus primeras tarjetas…", "Deine ersten Karten werden ausgewählt…",
                         "Scegliamo le tue prime carte…")
        } else if stats.inStudy == 0 {
            return Loc.t("Перенесите фразы из «Пойманных», чтобы начать.", "Move phrases from Caught to start learning.")
        } else if !plan.hasMore {
            return Loc.t("На сегодня всё — возвращайтесь завтра.", "All done for today — come back tomorrow.")
        } else if plan.goalReached && plan.pending.total == 0 {
            return Loc.t("Цель на сегодня выполнена — можно позаниматься ещё.", "Today's goal reached — you can keep going.")
        }
        return nil
    }

    // MARK: Lists

    /// Whether `which` is the list pushed — going back clears it.
    private func shows(_ which: LastScreen.StudyList) -> Binding<Bool> {
        Binding(get: { list == which },
                set: { shown in
                    if shown { list = which } else if list == which { list = nil }
                })
    }

    private func listRow(icon: String, title: String, subtitle: String, count: Int, id: String,
                         action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: Tokens.Space.s12) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(Tokens.Content.secondary)
                    .frame(width: 28)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .textStyle(Tokens.Text.headline)
                        .foregroundStyle(Tokens.Content.primary)
                    Text(subtitle)
                        .textStyle(Tokens.Text.footnote)
                        .foregroundStyle(Tokens.Content.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                Spacer(minLength: Tokens.Space.s8)
                Text("\(count)")
                    .textStyle(Tokens.Text.title3)
                    .foregroundStyle(Tokens.Content.primary)
                    .monospacedDigit()
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Tokens.Content.tertiary)
            }
            .padding(Tokens.Space.s16)
            .contentShape(Rectangle())
        }
        .buttonStyle(SwipeSafeButtonStyle())
        .glassPanel(cornerRadius: Tokens.Radius.card)
        .accessibilityLabel("\(title): \(count)")
        .accessibilityIdentifier(id)
    }
}

// MARK: - Pieces

/// A hero number with its label — the number is the chart.
private struct StatTile: View {
    let value: Int
    let label: String
    let id: String

    var body: some View {
        VStack(alignment: .center, spacing: 2) {
            Text("\(value)")
                .textStyle(Tokens.Text.largeTitle)
                .foregroundStyle(Tokens.Content.primary)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .contentTransition(.numericText())
            Text(label)
                .textStyle(Tokens.Text.footnote)
                .foregroundStyle(Tokens.Content.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(id)
    }
}

/// Answers per day for the last week: today's count as the hero number, the week as thin bars (one
/// series, one tone; today emphasised), weekday initials under them.
private struct ReviewsCard: View {
    let days: [DailyReviews]
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Tokens.Space.s8) {
            Text(Loc.t("Повторения", "Reviews"))
                .textStyle(Tokens.Text.headline)
                .foregroundStyle(Tokens.Content.primary)
            HStack(alignment: .bottom, spacing: Tokens.Space.s16) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(days.last?.count ?? 0)")
                        .textStyle(Tokens.Text.title1)
                        .foregroundStyle(Tokens.Content.primary)
                        .monospacedDigit()
                    Text(Loc.t("сегодня", "today"))
                        .textStyle(Tokens.Text.footnote)
                        .foregroundStyle(Tokens.Content.secondary)
                }
                .accessibilityElement(children: .combine)
                Spacer(minLength: 0)
                bars
            }
            .frame(maxHeight: .infinity, alignment: .bottom)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .padding(Tokens.Space.s16)
        .glassPanel(cornerRadius: Tokens.Radius.card)
    }

    private var bars: some View {
        let peak = max(days.map(\.count).max() ?? 0, 1)
        let barWidth: CGFloat = 14
        let totalWidth = CGFloat(days.count) * barWidth + CGFloat(max(days.count - 1, 0)) * Tokens.Space.s8
        return VStack(spacing: Tokens.Space.s4) {
            GeometryReader { geo in
                let height = max(36, geo.size.height)
                HStack(alignment: .bottom, spacing: Tokens.Space.s8) {
                    ForEach(Array(days.enumerated()), id: \.offset) { index, day in
                        let isToday = index == days.count - 1
                        ZStack(alignment: .bottom) {
                            // Baseline: a zero day still shows where its bar would stand.
                            Capsule().fill(Tokens.Hairline.default).frame(height: 1)
                            if day.count > 0 {
                                UnevenRoundedRectangle(topLeadingRadius: Tokens.Chart.barRadius,
                                                       topTrailingRadius: Tokens.Chart.barRadius)
                                    .fill(isToday ? Tokens.Chart.barEmphasis : Tokens.Chart.bar)
                                    .frame(height: max(3, height * CGFloat(day.count) / CGFloat(peak)))
                            }
                        }
                        .frame(width: barWidth, height: height, alignment: .bottom)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            }
            .frame(width: totalWidth)
            .frame(minHeight: 36, idealHeight: 36, maxHeight: 80)

            HStack(spacing: Tokens.Space.s8) {
                ForEach(Array(days.enumerated()), id: \.offset) { index, day in
                    let isToday = index == days.count - 1
                    Text(weekday(day.day))
                        .textStyle(Tokens.Text.caption2)
                        .foregroundStyle(isToday ? Tokens.Content.primary : Tokens.Content.tertiary)
                        .frame(width: barWidth)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Loc.t("Повторения за неделю", "Reviews this week"))
        .accessibilityValue(days.map { "\(weekdayName($0.day)): \($0.count)" }.joined(separator: ", "))
    }

    private func weekday(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = locale
        f.setLocalizedDateFormatFromTemplate("EEEEE")
        return f.string(from: date)
    }

    private func weekdayName(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = locale
        f.setLocalizedDateFormatFromTemplate("EEEE")
        return f.string(from: date)
    }
}

/// Cards by stage — new → learning → young → mature — as one part-to-whole bar (ordinal ramp, 2pt
/// gaps between segments) with a legend carrying every count.
private struct DistributionCard: View {
    let distribution: CardDistribution

    private var stages: [(label: String, count: Int, color: Color)] {
        [(Loc.t("Новые", "New"), distribution.new, Tokens.Chart.stage[0]),
         (Loc.t("Изучаются", "Learning"), distribution.learning, Tokens.Chart.stage[1]),
         (Loc.t("Молодые", "Young"), distribution.young, Tokens.Chart.stage[2]),
         (Loc.t("Зрелые", "Mature"), distribution.mature, Tokens.Chart.stage[3])]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Tokens.Space.s8) {
            HStack(alignment: .firstTextBaseline) {
                Text(Loc.t("Карточки", "Cards"))
                    .textStyle(Tokens.Text.headline)
                    .foregroundStyle(Tokens.Content.primary)
                Spacer()
                // Learned = past the learning steps (young + mature) — the green part of the bar.
                Text(Loc.t("изучено \(distribution.mature) из \(distribution.total)",
                           "\(distribution.mature) of \(distribution.total) learned",
                           "\(distribution.mature) sur \(distribution.total) apprises",
                           "\(distribution.mature) de \(distribution.total) aprendidas",
                           "\(distribution.mature) von \(distribution.total) gelernt",
                           "\(distribution.mature) di \(distribution.total) imparate"))
                    .textStyle(Tokens.Text.subhead)
                    .foregroundStyle(Tokens.Content.secondary)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            Spacer(minLength: 0)
            bar
            Spacer(minLength: 0)
            legend
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .padding(Tokens.Space.s16)
        .glassPanel(cornerRadius: Tokens.Radius.card)
    }

    private var bar: some View {
        GeometryReader { geo in
            let shown = stages.filter { $0.count > 0 }
            let gaps = Tokens.Chart.gap * CGFloat(max(shown.count - 1, 0))
            let width = max(geo.size.width - gaps, 0)
            HStack(spacing: Tokens.Chart.gap) {
                if shown.isEmpty {
                    Capsule().fill(Tokens.Fill.default)
                } else {
                    ForEach(shown, id: \.label) { stage in
                        Rectangle()
                            .fill(stage.color)
                            .frame(width: width * CGFloat(stage.count) / CGFloat(max(distribution.total, 1)))
                    }
                }
            }
            .clipShape(Capsule())
        }
        .frame(height: 12)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Loc.t("Карточки по стадиям", "Cards by stage"))
        .accessibilityValue(stages.map { "\($0.label) \($0.count)" }.joined(separator: ", "))
    }

    /// Always two columns, two rows — the card keeps its height whatever the counts.
    private var legend: some View {
        Grid(alignment: .leading, horizontalSpacing: Tokens.Space.s12, verticalSpacing: Tokens.Space.s8) {
            GridRow { legendItem(stages[0]); legendItem(stages[1]) }
            GridRow { legendItem(stages[2]); legendItem(stages[3]) }
        }
    }

    private func legendItem(_ stage: (label: String, count: Int, color: Color)) -> some View {
        HStack(spacing: Tokens.Space.s4) {
            RoundedRectangle(cornerRadius: 2).fill(stage.color).frame(width: 10, height: 10)
            Text(stage.label)
                .textStyle(Tokens.Text.subhead)
                .foregroundStyle(Tokens.Content.secondary)
            Text("\(stage.count)")
                .textStyle(Tokens.Text.subhead)
                .foregroundStyle(Tokens.Content.primary)
                .monospacedDigit()
        }
        .lineLimit(1)
        .minimumScaleFactor(0.75)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Responsive vertical stack

private struct DashboardFlexConfig: Equatable {
    let weight: CGFloat
    let maxExtra: CGFloat
    static let fixed = DashboardFlexConfig(weight: 0, maxExtra: 0)
}

private struct DashboardFlexKey: LayoutValueKey {
    static let defaultValue: DashboardFlexConfig = .fixed
}

private extension View {
    func dashboardFlexWeight(_ weight: CGFloat, maxExtra: CGFloat) -> some View {
        layoutValue(key: DashboardFlexKey.self, value: DashboardFlexConfig(weight: weight, maxExtra: maxExtra))
    }
}

/// Vertical stack that lays cards out at their natural height when taller than the viewport (so
/// `VerticalScrollView` scrolls smoothly under large Dynamic Type), and smoothly distributes spare
/// vertical room across flexible cards when the dashboard fits on one screen — eliminating dead
/// empty space above the floating tab bar across all iPhone sizes and text scales.
private struct StudyDashboardStack: Layout {
    let spacing: CGFloat
    let targetHeight: CGFloat

    private func heights(for subviews: Subviews, width: CGFloat?) -> [CGFloat] {
        let base = subviews.map {
            $0.sizeThatFits(ProposedViewSize(width: width, height: nil)).height
        }
        let gaps = spacing * CGFloat(max(subviews.count - 1, 0))
        let naturalTotal = base.reduce(0, +) + gaps
        var remaining = max(0, targetHeight - naturalTotal)
        guard remaining > 0 else { return base }

        var result = base
        var extras = Array(repeating: CGFloat(0), count: subviews.count)
        let configs = subviews.map { $0[DashboardFlexKey.self] }

        // Water-filling pass: share remaining height proportionally up to each card's maxExtra cap.
        for _ in 0..<subviews.count where remaining > 0.5 {
            var activeWeight: CGFloat = 0
            for i in subviews.indices where configs[i].weight > 0 && extras[i] < configs[i].maxExtra {
                activeWeight += configs[i].weight
            }
            guard activeWeight > 0 else { break }
            var used: CGFloat = 0
            for i in subviews.indices where configs[i].weight > 0 && extras[i] < configs[i].maxExtra {
                let share = remaining * (configs[i].weight / activeWeight)
                let add = min(share, configs[i].maxExtra - extras[i])
                extras[i] += add
                result[i] += add
                used += add
            }
            if used <= 0.01 { break }
            remaining -= used
        }
        return result
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width
        let cardHeights = heights(for: subviews, width: width)
        let gaps = spacing * CGFloat(max(subviews.count - 1, 0))
        let totalHeight = cardHeights.reduce(0, +) + gaps
        let resolvedWidth = width ?? subviews.map { $0.sizeThatFits(.unspecified).width }.max() ?? 0
        return CGSize(width: resolvedWidth, height: totalHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let cardHeights = heights(for: subviews, width: bounds.width)
        var y = bounds.minY
        for (index, subview) in subviews.enumerated() {
            let h = cardHeights[index]
            subview.place(
                at: CGPoint(x: bounds.minX, y: y),
                anchor: .topLeading,
                proposal: ProposedViewSize(width: bounds.width, height: h)
            )
            y += h + spacing
        }
    }
}
