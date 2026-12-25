// Copyright 2020 Catamorphic, Co. Licensed under the Apache License, Version 2.0: see NOTICE and LICENSE-APACHE.
// Changed by rule-forks from the original. The changes are in the history of this repository.

import Cardinal
import Throttle

struct ReconnectionTimer {
    private let maxDelay: Duration

    private let resetInterval: Duration

    private var failures: Cardinal = .zero

    private var opened: ContinuousClock.Instant?

    init(maxDelay: Double, resetInterval: Double) {
        self.maxDelay = Duration(clamping: maxDelay)
        self.resetInterval = Duration(clamping: resetInterval)
    }
}

extension ReconnectionTimer {
    mutating func connected() {
        opened = .now
    }

    mutating func reconnectDelay(baseDelay: Double) -> Double {
        failures += .one
        if let opened, opened.duration(to: .now) >= resetInterval { failures = .zero }
        opened = nil
        let half = longest(from: Duration(clamping: baseDelay)) / .seconds(2)
        return half + Double.random(in: 0...half)
    }

    private func longest(from first: Duration) -> Duration {
        do throws(Throttle.Error) {
            return try Throttle.Backoff(first: min(first, maxDelay), ceiling: maxDelay).delay(after: failures + .one)
        } catch {
            return .zero
        }
    }
}
