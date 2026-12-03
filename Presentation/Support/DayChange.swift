//
//  DayChange.swift
//  EnglishHelper — Presentation
//
//  "The calendar day may have changed" for an app that keeps running. A screen that counts by the day
//  (the Study numbers, a practice session) works its day out when it counts; the app may then stay in
//  memory past midnight — open, or a night in the background — and nothing counted again: `onAppear`
//  doesn't run when the app comes back from the background, so the day's count stayed the day before's
//  until a relaunch (GST-18). The triggers — all three, none covers every case:
//  - back in the foreground (`scenePhase` → active): a night in the background — a suspended app may
//    never get the notifications below;
//  - `NSCalendarDayChanged`: midnight with the app open (the system calendar's day, its time zone);
//  - `UIApplication.significantTimeChangeNotification`: a new time zone, the clock put right, DST.
//  They fire often (every return to the app) and twice at midnight: the action checks whether the day
//  really changed, which is cheap, and counts only then.
//

import SwiftUI
import UIKit
import Combine

extension View {
    /// Runs `action` whenever the calendar day may have changed under the running app.
    func onDayMayHaveChanged(_ action: @escaping @MainActor () -> Void) -> some View {
        modifier(DayChangeTriggers(action: action))
    }
}

private struct DayChangeTriggers: ViewModifier {
    let action: @MainActor () -> Void
    @Environment(\.scenePhase) private var scenePhase

    func body(content: Content) -> some View {
        content
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { action() }
            }
            // Posted on whatever thread noticed the day change.
            .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)
                .receive(on: DispatchQueue.main)) { _ in action() }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
                action()
            }
    }
}
