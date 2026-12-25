import Foundation

#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif

final class Server: URLProtocol {
    nonisolated(unsafe) static var player: Player?

    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override class func canInit(with request: URLRequest) -> Bool { true }

    override func startLoading() {
        guard let answer = Self.player?.answer(request), let url = request.url,
            let response = HTTPURLResponse(url: url, statusCode: answer.status, httpVersion: nil, headerFields: ["Content-Type": "text/event-stream"])
        else { return }
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        for piece in answer.pieces { client?.urlProtocol(self, didLoad: Data(piece)) }
        if let failure = answer.failure {
            client?.urlProtocol(self, didFailWithError: NSError(domain: NSURLErrorDomain, code: failure))
        } else {
            client?.urlProtocolDidFinishLoading(self)
        }
    }

    override func stopLoading() {}
}
