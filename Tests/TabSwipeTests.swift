//
//  TabSwipeTests.swift
//  EnglishHelper — Tests
//
//  The swipe-between-tabs decision table: neighbours at both ends, what counts as a horizontal swipe,
//  when a finished pan commits, and which tabs let a swipe start on a List row (rows carry swipe
//  actions — Study on both edges, History swipe-left to delete).
//

import Testing
import Foundation
import CoreGraphics
import Presentation

@Suite struct TabSwipeTests {

    @Test func neighboursFollowTheTabBarAndStopAtTheEnds() {
        #expect(TabSwipe.order == ["library", "out", "in", "history"])
        #expect(TabSwipe.neighbour(of: "out", .next) == "in")
        #expect(TabSwipe.neighbour(of: "out", .previous) == "library")
        #expect(TabSwipe.neighbour(of: "library", .previous) == nil)   // first tab
        #expect(TabSwipe.neighbour(of: "history", .next) == nil)       // last tab
        #expect(TabSwipe.neighbour(of: "unknown", .next) == nil)
    }

    @Test func onlyClearlyHorizontalPansStart() {
        #expect(TabSwipe.startDirection(velocity: CGPoint(x: -800, y: 100)) == .next)      // finger left
        #expect(TabSwipe.startDirection(velocity: CGPoint(x: 800, y: -100)) == .previous)  // finger right
        #expect(TabSwipe.startDirection(velocity: CGPoint(x: 300, y: 900)) == nil)         // a scroll
        #expect(TabSwipe.startDirection(velocity: CGPoint(x: 500, y: 400)) == nil)         // diagonal
    }

    @Test func commitsOnDistanceOrQuickFlick() {
        #expect(TabSwipe.commits(.next, translation: CGPoint(x: -80, y: 10), velocity: .zero))
        #expect(TabSwipe.commits(.previous, translation: CGPoint(x: 40, y: 5), velocity: CGPoint(x: 900, y: 0)))
        #expect(!TabSwipe.commits(.next, translation: CGPoint(x: -40, y: 5), velocity: CGPoint(x: -100, y: 0)))
        #expect(!TabSwipe.commits(.next, translation: CGPoint(x: 80, y: 0), velocity: .zero))   // went back
        #expect(!TabSwipe.commits(.next, translation: CGPoint(x: -80, y: 120), velocity: .zero)) // turned vertical
    }

    @Test func rowPoliciesMatchEachScreensSwipeActions() {
        #expect(TabSwipe.rowPolicy(for: "library") == .none)          // leading + trailing actions
        #expect(TabSwipe.rowPolicy(for: "history") == .previousOnly)  // trailing delete only
        #expect(TabSwipe.rowPolicy(for: "out") == .any)
    }

    @Test func tabSelectionPersistsAndValidates() {
        let suite = "tech.10xt.englishhelper.tests.tabSelection.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }

        #expect(TabSelection.load(from: defaults) == "out")

        for tab in TabSwipe.order {
            TabSelection.save(tab, to: defaults)
            #expect(TabSelection.load(from: defaults) == tab)
        }

        // Legacy removed "photo" tab maps to unified "in" (Get it).
        defaults.set("photo", forKey: TabSelection.storageKey)
        #expect(TabSelection.load(from: defaults) == "in")

        // Unknown tab IDs are ignored on save and fall back to default on load.
        TabSelection.save("library", to: defaults)
        TabSelection.save("bogus", to: defaults)
        #expect(TabSelection.load(from: defaults) == "library")
        defaults.set("bogus", forKey: TabSelection.storageKey)
        #expect(TabSelection.load(from: defaults) == "out")
    }
}
