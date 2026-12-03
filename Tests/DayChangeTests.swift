//
//  DayChangeTests.swift
//  EnglishHelperTests
//
//  GST-18: the app stays in memory past midnight — open, or a night in the background — and the Study
//  numbers are the new day's without a relaunch. The clock and the calendar (the user's time zone) are
//  injected; RootView calls `refreshIfDayChanged()` on every trigger (back in the foreground,
//  `NSCalendarDayChanged`, a significant time change), so the tests call it as it would.
//

import Testing
import Foundation
import Domain
import Adapters
import Presentation

@Suite @MainActor struct DayChangeTests {
    /// The user's time zone: Moscow, UTC+3. Local midnight is 21:00 UTC, so 23:30 and 00:05 local are
    /// ONE day in UTC — a day counted in UTC (or in the time zone the app started in) would miss it.
    private var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Moscow")!
        return c
    }

    /// December `day`, `hour`:`minute` on the user's clock.
    private func local(_ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    /// A clock the test moves (past midnight).
    private final class Clock: @unchecked Sendable {
        var now: Date
        init(_ now: Date) { self.now = now }
    }

    private let phrase = Domain.Expression(en: "break the ice", ru: "растопить лёд",
                                           createdAt: Date(timeIntervalSinceReferenceDate: 780_000_000))

    /// The dashboard over one phrase moved into flashcards (its two new cards), on `clock`.
    private func make(clock: Clock) -> (StudyDashboardViewModel, FlashcardsInteractor) {
        let cards = MockReviewCardRepository(seed: CardDirection.allCases.map {
            ReviewCard(expressionID: phrase.id, direction: $0, due: local(1, 12))
        })
        let flashcards = FlashcardsInteractor(expressions: MockExpressionRepository(seed: [phrase]), cards: cards,
                                              dailyGoal: { 5 }, calendar: calendar)
        let dashboard = StudyDashboardViewModel(flashcards: flashcards,
                                                pronounce: PlayPronunciationInteractor(synthesizer: MockSpeechSynthesizing()),
                                                now: { clock.now })
        return (dashboard, flashcards)
    }

    private func waitUntil(_ condition: () -> Bool, timeout: Duration = .seconds(2)) async throws {
        let clock = ContinuousClock()
        let begin = clock.now
        while !condition() {
            if clock.now - begin > timeout { return }
            try await Task.sleep(for: .milliseconds(10))
        }
    }

    /// Answered late in the evening; the dashboard stays in memory past the user's midnight; back on it,
    /// the day's count, the goal and the week's bars are the new day's — not the day before's until a
    /// relaunch.
    @Test func theDashboardCountsTheNewDayAfterMidnight() async throws {
        let clock = Clock(local(2, 23, 30))
        let (dashboard, flashcards) = make(clock: clock)
        let card = try #require(try await flashcards.queue(now: clock.now).first)
        _ = try await flashcards.rate(card.card, .good, now: clock.now)
        await dashboard.load()
        #expect(dashboard.stats?.today.studied == 1)
        #expect(dashboard.stats?.reviewsToday == 1)

        clock.now = local(3, 0, 5)                       // the same day in UTC
        await dashboard.refreshIfDayChanged()
        let stats = try #require(dashboard.stats)
        #expect(stats.today.studied == 0)
        #expect(!stats.today.goalReached)
        #expect(stats.reviewsToday == 0)
        #expect(stats.reviewsByDay.last?.day == local(3, 0))
        #expect(stats.reviewsByDay.dropLast().last?.count == 1)   // the answer is yesterday's bar now
    }

    /// Back from the background on the same day: the numbers aren't worked out again (the triggers
    /// fire on every return to the app and twice at midnight — counting is for a new day only).
    @Test func theSameDayIsNotCountedAgain() async throws {
        let clock = Clock(local(2, 10))
        let (dashboard, flashcards) = make(clock: clock)
        await dashboard.load()
        #expect(dashboard.stats?.today.studied == 0)

        let card = try #require(try await flashcards.queue(now: clock.now).first)
        _ = try await flashcards.rate(card.card, .good, now: clock.now)
        clock.now = local(2, 23, 59)
        await dashboard.refreshIfDayChanged()
        #expect(dashboard.stats?.today.studied == 0, "counted again on the same day")

        await dashboard.load()                           // what onAppear does
        #expect(dashboard.stats?.today.studied == 1)
    }

    /// Never counted yet (the launch's own count is under way): nothing to refresh — no second count
    /// racing the first.
    @Test func nothingCountedNothingRefreshed() async {
        let clock = Clock(local(2, 10))
        let (dashboard, _) = make(clock: clock)
        await dashboard.refreshIfDayChanged()
        #expect(dashboard.stats == nil)
    }

    /// A session open across midnight: today's answers per card (the day's limit of three) and the goal
    /// line are the new day's. Answered twice before midnight, the card comes back after it — the
    /// third answer is the new day's first, not the day's last.
    @Test func aSessionAcrossMidnightCountsTheNewDay() async throws {
        let clock = Clock(local(2, 23, 50))
        let (dashboard, _) = make(clock: clock)
        await dashboard.load()
        dashboard.startPractice()
        let session = try #require(dashboard.session)
        await session.start()
        #expect(session.current?.card.direction == .recognition)

        for answer in 1...2 {
            session.reveal()
            session.rate(.again)
            try await waitUntil { session.reviewedCount == answer }
            #expect(session.phase == .studying)          // a learning step: back in a minute
            clock.now = clock.now.addingTimeInterval(60)
        }

        clock.now = local(3, 0, 5)
        await dashboard.refreshIfDayChanged()
        #expect(dashboard.session != nil, "a card on screen stays")
        #expect(session.plan?.studied == 0)
        #expect(session.plan?.available.learning == 1)   // the new day's plan: the card, mid-steps, waits today

        session.reveal()
        session.rate(.again)
        try await waitUntil { session.reviewedCount == 3 }
        #expect(session.phase == .studying, "the day before's answers held the card back")
        #expect(session.current?.card.direction == .recognition)
    }

    /// The set done in the evening ("come back tomorrow"), the session left on screen overnight: the new
    /// day closes it — its set was the day before's — and the dashboard under it shows the new day,
    /// where the recall card is waiting now (its recognition graduated on an earlier day).
    @Test func aFinishedSessionClosesOnTheNewDay() async throws {
        let clock = Clock(local(2, 23))
        let (dashboard, _) = make(clock: clock)
        await dashboard.load()
        dashboard.startPractice()
        let session = try #require(dashboard.session)
        await session.start()
        session.reveal()
        session.rate(.good)                              // the 10-minute step, back within the session
        try await waitUntil { session.reviewedCount == 1 }
        clock.now = local(2, 23, 10)
        session.reveal()
        session.rate(.good)                              // graduates
        try await waitUntil { session.phase == .finished }
        #expect(session.canStudyMore == false)
        await dashboard.load()                           // the dashboard under it: done for today
        #expect(dashboard.stats?.today.hasMore == false)

        await dashboard.refreshIfDayChanged()            // still the same day
        #expect(dashboard.session != nil)

        clock.now = local(3, 8)
        await dashboard.refreshIfDayChanged()
        #expect(dashboard.session == nil, "the finished set of the day before stayed on screen")
        let plan = try #require(dashboard.stats?.today)
        #expect(plan.studied == 0)
        #expect(plan.hasMore)
        #expect(plan.nextSet.new == 1)                   // the recall card
    }
}
