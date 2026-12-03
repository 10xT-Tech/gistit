//
//  UITestClock.swift
//  EnglishHelper — App (DEBUG only)
//
//  XCUI, `-uiTestNextDayOnReturn`: the day changes under the running app (GST-18) — a test can't
//  wait for midnight or set the Simulator's clock. The Study clock (the dashboard's and its practice
//  sessions') runs a calendar day ahead of the real one for every time the app has gone to the
//  background: press Home, come back, and it is "tomorrow", in the same process.
//

#if DEBUG
import Foundation
import UIKit

final class UITestClock: @unchecked Sendable {
    static let shared = UITestClock()

    private let lock = NSLock()
    private var daysAhead = 0
    private var observer: NSObjectProtocol?

    private init() {
        observer = NotificationCenter.default.addObserver(
            forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: .main
        ) { [weak self] _ in
            self?.moveADayAhead()
        }
    }

    private func moveADayAhead() {
        lock.withLock { daysAhead += 1 }
    }

    /// Now, `daysAhead` calendar days on (the same time of day, whatever the DST).
    func now() -> Date {
        let days = lock.withLock { daysAhead }
        let real = Date()
        return Calendar.autoupdatingCurrent.date(byAdding: .day, value: days, to: real) ?? real
    }
}
#endif
