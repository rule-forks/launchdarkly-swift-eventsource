import Testing

@testable import LDSwiftEventSource

@Suite struct `ReconnectionTimer Tests` {
    @Test func `each pause doubles up to the longest one`() {
        var timer = ReconnectionTimer(maxDelay: 30, resetInterval: 60)
        for longest in [2.0, 4, 8, 16, 30, 30] {
            #expect((longest / 2...longest).contains(timer.reconnectDelay(baseDelay: 1)))
        }
    }

    @Test func `a connection that stayed open starts the pauses again`() {
        var timer = ReconnectionTimer(maxDelay: 30, resetInterval: 0)
        for _ in 0..<5 { _ = timer.reconnectDelay(baseDelay: 1) }
        timer.connected()
        #expect((0.5...1).contains(timer.reconnectDelay(baseDelay: 1)))
        #expect((1.0...2).contains(timer.reconnectDelay(baseDelay: 1)))
    }

    @Test func `a pause is never longer than the longest one`() {
        var timer = ReconnectionTimer(maxDelay: 2, resetInterval: 60)
        #expect((1.0...2).contains(timer.reconnectDelay(baseDelay: .infinity)))
        #expect(timer.reconnectDelay(baseDelay: 0) == 0)
    }

    @Test func `a longest pause of zero is no pause`() {
        var timer = ReconnectionTimer(maxDelay: 0, resetInterval: 60)
        #expect(timer.reconnectDelay(baseDelay: 5) == 0)
    }
}
