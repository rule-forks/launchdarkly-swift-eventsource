import Foundation
import LDSwiftEventSource

#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif

final class Player: @unchecked Sendable {
    let script: Script
    let lock = NSLock()
    let ended = DispatchSemaphore(value: 0)
    var lines: [String] = []
    var next = 0
    var failures = 0
    var open = false
    var over = false
    var source: EventSource?

    init(_ script: Script) {
        self.script = script
    }

    static func play(_ script: Script) -> String {
        let player = Player(script)
        Server.player = player
        var config = EventSource.Config(handler: player, url: URL(string: "http://example.com/stream?a=b")!)
        script.write(to: &config)
        config.connectionErrorHandler = player.judge
        let session = URLSessionConfiguration.default
        session.protocolClasses = [Server.self]
        config.urlSessionConfiguration = session
        let source = EventSource(config: config)
        player.source = source
        player.write("before \(source.getLastEventId() ?? "nil")")
        source.start()
        let answered = player.ended.wait(timeout: .now() + 10) == .success
        player.write("after \(source.getLastEventId() ?? "nil") \(answered)")
        source.stop()
        player.source = nil
        return player.lock.withLock { player.lines }.joined(separator: "\n")
    }

    func write(_ line: String) {
        lock.withLock { lines.append(line) }
    }

    var last: String { source?.getLastEventId()?.debugDescription ?? "nil" }

    func judge(_ error: any Error) -> ConnectionErrorAction {
        failures += 1
        over = failures >= script.patience || next > script.answers.count
        write("judge \(described(error)) \(over)")
        if over, !open { ended.signal() }
        return over ? .shutdown : .proceed
    }

    func described(_ error: any Error) -> String {
        switch error {
        case let error as UnsuccessfulResponseError: "status \(error.responseCode)"
        case is StreamClosedByServerError: "closed by the server"
        default: "\((error as NSError).domain) \((error as NSError).code)"
        }
    }

    func answer(_ request: URLRequest) -> Script.Answer {
        let headers = (request.allHTTPHeaderFields ?? [:]).map { "\($0): \($1)" }.sorted()
        write("request \(request.httpMethod ?? "-") \(request.url?.absoluteString ?? "-") \(headers) \(request.timeoutInterval)")
        defer { next += 1 }
        return next < script.answers.count ? script.answers[next] : Script.Answer(status: 204, pieces: [], failure: nil)
    }
}

extension Player: EventHandler {
    func onOpened() {
        open = true
        write("opened \(last)")
    }

    func onClosed() {
        open = false
        write("closed \(last)")
        if over { ended.signal() }
    }

    func onMessage(eventType: String, messageEvent: MessageEvent) {
        write("message \(eventType.debugDescription) \(messageEvent.data.debugDescription) \(messageEvent.lastEventId.debugDescription) \(last)")
    }

    func onComment(comment: String) { write("comment \(comment.debugDescription) \(last)") }

    func onError(error: any Error) { write("error \(described(error)) \(last)") }
}
