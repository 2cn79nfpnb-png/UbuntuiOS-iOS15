// SPDX-License-Identifier: GPL-2.0-or-later

import Foundation

/// Back-deployable sleep for the iOS 15 floor: Swift's `Task.sleep(for:)`
/// and `Duration` need iOS 16, while the nanosecond overload has been
/// available since Swift concurrency shipped on iOS 13.
public enum TaskSleep {
    public static func seconds(_ seconds: TimeInterval) async {
        let clamped = max(0, seconds)
        let nanoseconds = UInt64(clamped * 1_000_000_000)
        try? await Task.sleep(nanoseconds: nanoseconds)
    }
}
