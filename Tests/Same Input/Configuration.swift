import Foundation
import LDSwiftEventSource

#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif

extension Script {
    func write(to config: inout EventSource.Config) {
        config.method = method
        config.body = body.map { Data($0.utf8) }
        config.headers = headers
        config.lastEventId = lastEventId
        config.reconnectTime = 0.0001
        config.maxReconnectTime = 0.0002
        config.idleTimeout = idleTimeout
        switch transform {
        case 1: config.headerTransform = { $0.filter { $0.key != "Last-Event-Id" } }
        case 2: config.headerTransform = { $0.merging(["X-A": "2"]) { $1 } }
        default: break
        }
    }

    var configured: String {
        var config = EventSource.Config(handler: Player(self), url: URL(string: "http://example.com")!)
        let session = URLSessionConfiguration.ephemeral
        session.allowsCellularAccess = patience > 2
        session.httpAdditionalHeaders = headers
        session.timeoutIntervalForRequest = 5
        session.timeoutIntervalForResource = idleTimeout * 3
        session.httpMaximumConnectionsPerHost = patience
        config.urlSessionConfiguration = session
        session.httpMaximumConnectionsPerHost = 99
        write(to: &config)
        let read = config.urlSessionConfiguration
        let additional = (read.httpAdditionalHeaders ?? [:]).map { "\($0): \($1)" }.sorted()
        let answers = [200, 204, 500].map { config.connectionErrorHandler(UnsuccessfulResponseError(responseCode: $0)) }
        return "\(read.allowsCellularAccess) \(additional) \(read.timeoutIntervalForRequest) \(read.timeoutIntervalForResource) "
            + "\(read.httpMaximumConnectionsPerHost) \(config.headerTransform(headers).sorted { $0.key < $1.key }) \(answers) "
            + "\(EventSource(config: config).getLastEventId() ?? "nil") \(config.backoffResetThreshold)"
    }
}
