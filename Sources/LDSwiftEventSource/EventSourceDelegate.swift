// Copyright 2020 Catamorphic, Co. Licensed under the Apache License, Version 2.0: see NOTICE and LICENSE-APACHE.
// Changed by rule-forks from the original. The changes are in the history of this repository.

import Foundation

#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif

#if canImport(os)
    import os
#endif

// SAFETY: every variable is read and written on `queue` alone, which the session's callbacks run on too.
final class EventSourceDelegate: NSObject, @unchecked Sendable {
    private let queue = DispatchQueue(label: "ESDelegateQueue")

    private let config: EventSource.Config

    private let log: Log

    private let parser: EventParser

    private var timer: ReconnectionTimer

    private var session: URLSession?

    private var task: URLSessionDataTask?

    private var state: ReadyState = .raw {
        didSet { log(.debug, "State: %@ -> %@", "\(oldValue)", "\(state)") }
    }

    init(config: EventSource.Config) {
        self.config = config
        #if canImport(os)
            self.log = Log(config.logger)
        #else
            self.log = Log()
        #endif
        self.parser = EventParser(
            handler: config.handler,
            initialEventId: config.lastEventId,
            initialRetry: config.reconnectTime
        )
        self.timer = ReconnectionTimer(maxDelay: config.maxReconnectTime, resetInterval: config.backoffResetThreshold)
    }
}

extension EventSourceDelegate {
    func start() {
        queue.async { [weak self] in
            guard let self else { return }
            guard state == .raw else {
                log(.info, "start() called on already-started EventSource object. Returning")
                return
            }
            state = .connecting
            session = createSession()
            connect()
        }
    }

    func stop() {
        queue.async {
            let previous = self.state
            self.state = .shutdown
            self.task?.cancel()
            if previous == .open { self.config.handler.onClosed() }
            self.session?.invalidateAndCancel()
            self.session = nil
        }
    }

    func getLastEventId() -> String { parser.getLastEventId() }

    func createSession() -> URLSession {
        let operations = OperationQueue()
        // SAFETY: the operation queue holds it unowned; the session holds both, this object as its delegate.
        unsafe operations.underlyingQueue = queue
        return URLSession(configuration: config.urlSessionConfiguration, delegate: self, delegateQueue: operations)
    }

    func createRequest() -> URLRequest {
        var request = URLRequest(
            url: config.url,
            cachePolicy: .reloadIgnoringLocalAndRemoteCacheData,
            timeoutInterval: config.idleTimeout
        )
        request.httpMethod = config.method
        request.httpBody = config.body
        let last = parser.getLastEventId()
        if !last.isEmpty { request.setValue(last, forHTTPHeaderField: "Last-Event-Id") }
        request.allHTTPHeaderFields = config.headerTransform(
            request.allHTTPHeaderFields?.merging(config.headers) { $1 } ?? config.headers
        )
        return request
    }

    func dispatchError(error: any Swift.Error) -> ConnectionErrorAction {
        let action = config.connectionErrorHandler(error)
        if action != .shutdown { config.handler.onError(error: error) }
        return action
    }

    private func connect() {
        log(.info, "Starting EventSource client")
        task = session?.dataTask(with: createRequest())
        task?.resume()
    }

    private func failure(of error: (any Swift.Error)?) -> (any Swift.Error)? {
        guard let error else {
            log(.info, "Connection unexpectedly closed.")
            return StreamClosedByServerError()
        }
        guard (error as NSError).code != NSURLErrorCancelled else { return nil }
        log(.info, "Connection error: %@", error.localizedDescription)
        return error
    }
}

extension EventSourceDelegate: URLSessionDataDelegate {
    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: (any Swift.Error)?) {
        let retry = parser.reset()
        guard state != .shutdown else { return }
        let ended = failure(of: error).map { dispatchError(error: $0) == .shutdown } ?? false
        if ended { log(.info, "Connection has been explicitly shut down by error handler") }
        if state == .open { config.handler.onClosed() }
        guard !ended else {
            state = .shutdown
            return
        }
        state = .closed
        let delay = timer.reconnectDelay(baseDelay: retry)
        #if canImport(os)
            // SAFETY: the format reads one floating-point number, and `delay` is the one it is given.
            unsafe log(.info, "Waiting %@ seconds before reconnecting...", String(format: "%.3f", delay))
        #endif
        queue.asyncAfter(deadline: .now() + delay) { [weak self] in
            self?.connect()
        }
    }

    func urlSession(
        _ session: URLSession,
        dataTask: URLSessionDataTask,
        didReceive response: URLResponse,
        completionHandler: @escaping @Sendable (URLSession.ResponseDisposition) -> Void
    ) {
        log(.debug, "Initial reply received")
        guard state != .shutdown, let status = (response as? HTTPURLResponse)?.statusCode else {
            completionHandler(.cancel)
            return
        }
        if (200..<300).contains(status), status != 204 {
            timer.connected()
            state = .open
            config.handler.onOpened()
            completionHandler(.allow)
        } else {
            log(.info, "Unsuccessful response: %@", String(status))
            if dispatchError(error: UnsuccessfulResponseError(responseCode: status)) == .shutdown {
                log(.info, "Connection has been explicitly shut down by error handler")
                state = .shutdown
            }
            completionHandler(.cancel)
        }
    }

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        parser.receive(data)
    }
}
