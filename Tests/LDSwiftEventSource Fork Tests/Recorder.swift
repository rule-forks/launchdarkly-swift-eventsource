import Foundation
import Synchronization

@testable import LDSwiftEventSource

final class Recorder: EventHandler {
    // SAFETY: a lock, because the handler's calls are synchronous. Each access adds or copies lines.
    private let lines = Mutex<[String]>([])

    var heard: [String] { lines.withLock { $0 } }

    func onOpened() { write("opened") }

    func onClosed() { write("closed") }

    func onMessage(eventType: String, messageEvent: MessageEvent) {
        write("\(eventType) | \(messageEvent.data) | \(messageEvent.lastEventId)")
    }

    func onComment(comment: String) { write("comment | \(comment)") }

    func onError(error: any Error) { write("error") }

    private func write(_ line: String) { lines.withLock { $0.append(line) } }
}

extension Recorder {
    static func heard(_ pieces: [Data], lastEventId: String = "") -> [String] {
        let recorder = Recorder()
        let parser = EventParser(handler: recorder, initialEventId: lastEventId, initialRetry: 1)
        for piece in pieces { parser.receive(piece) }
        return recorder.heard
    }
}
