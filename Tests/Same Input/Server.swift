import Foundation

#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif

final class Server: URLProtocol {
    nonisolated(unsafe) static var player: Player?

    // URLSession on Apple platforms may drop data that it has not handed to its delegate when a connection ends,
    // and holds data back until the delegate has answered the response. On Linux it does neither.
    #if canImport(Darwin)
        static let waits = true
    #else
        static let waits = false
    #endif

    var stopped = false

    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override class func canInit(with request: URLRequest) -> Bool { true }

    override func startLoading() {
        guard let answer = Self.player?.answer(request), let url = request.url,
            let response = HTTPURLResponse(url: url, statusCode: answer.status, httpVersion: nil, headerFields: ["Content-Type": "text/event-stream"])
        else { return }
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        // Each step waits for the one before it: the response is answered, then the data arrives, then the end.
        let count = answer.pieces.reduce(0) { $0 + $1.count }
        pause()
        guard !stopped else { return }
        for piece in answer.pieces { client?.urlProtocol(self, didLoad: Data(piece)) }
        if count > 0 { arrive(Int64(count)) }
        guard !stopped else { return }
        if let failure = answer.failure {
            client?.urlProtocol(self, didFailWithError: NSError(domain: NSURLErrorDomain, code: failure))
        } else {
            client?.urlProtocolDidFinishLoading(self)
        }
    }

    override func stopLoading() { stopped = true }

    // The task counts the bytes that have reached it. Nothing reports the call of its delegate, so a pause follows.
    private func arrive(_ count: Int64) {
        var pauses = 0
        while !stopped, pauses < 5, let task, task.countOfBytesReceived < count {
            pause()
            pauses += 1
        }
        pause()
    }

    // Waits on the thread that loads, where `stopLoading` is called too, and lets what is queued on it run.
    private func pause() {
        guard Self.waits else { return }
        let end = Date(timeIntervalSinceNow: 0.001)
        while Date() < end {
            if !RunLoop.current.run(mode: .default, before: end) { Thread.sleep(forTimeInterval: 0.0005) }
        }
    }
}
