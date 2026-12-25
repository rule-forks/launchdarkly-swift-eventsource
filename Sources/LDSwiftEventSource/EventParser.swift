// Copyright 2020 Catamorphic, Co. Licensed under the Apache License, Version 2.0: see NOTICE and LICENSE-APACHE.
// Changed by rule-forks from the original. The changes are in the history of this repository.

import Foundation
import Synchronization
import WHATWG_HTML
import WHATWG_HTML_Server_Sent_Events

final class EventParser {
    private let handler: any EventHandler

    private var source: WHATWG.HTML.Event.Source

    // SAFETY: a lock, because `getLastEventId()` answers at once on any thread. Each access copies one string.
    private let last: Mutex<String>

    init(handler: any EventHandler, initialEventId: String, initialRetry: TimeInterval) {
        self.handler = handler
        self.source = WHATWG.HTML.Event.Source(reconnectionTime: Duration(clamping: initialRetry))
        self.last = Mutex(initialEventId)
    }
}

extension EventParser {
    func receive(_ data: Data) {
        var rest = data[...]
        while !rest.isEmpty {
            let line = rest.prefix(rest.prefix { $0 != 0x0A && $0 != 0x0D }.count + 1)
            rest = rest.dropFirst(line.count)
            let parts = source.receive(line)
            if let id = source.lastEventID { last.withLock { $0 = id.description } }
            for part in parts { deliver(part) }
        }
    }

    func parse(line: String) {
        receive(Data("\(line)\n".utf8))
    }

    func getLastEventId() -> String { last.withLock { $0 } }

    func reset() -> TimeInterval {
        source.reestablish()
        return source.reconnectionTime / .seconds(1)
    }

    private func deliver(_ part: WHATWG.HTML.Event.Stream.Part) {
        switch part {
        case .comment(let comment):
            handler.onComment(comment: comment)

        case .event(let event):
            handler.onMessage(
                eventType: (event.type ?? .message).description,
                messageEvent: MessageEvent(data: event.data ?? "", lastEventId: getLastEventId())
            )
        }
    }
}
