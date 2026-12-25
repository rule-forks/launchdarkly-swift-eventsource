// Copyright 2020 Catamorphic, Co. Licensed under the Apache License, Version 2.0: see NOTICE and LICENSE-APACHE.
// Changed by rule-forks from the original. The changes are in the history of this repository.

public import Foundation

#if canImport(FoundationNetworking)
    public import FoundationNetworking
#endif

#if canImport(os)
    public import os.log
#endif

extension EventSource {
    public struct Config {
        public let handler: any EventHandler

        public let url: URL

        public var method: String = "GET"

        public var body: Data?

        public var headers: [String: String] = [:]

        public var headerTransform: HeaderTransform = { $0 }

        public var lastEventId: String = ""

        #if canImport(os)
            public var logger: OSLog = OSLog(subsystem: "com.launchdarkly.swift-eventsource", category: "LDEventSource")
        #endif

        public var reconnectTime: TimeInterval = 1.0

        public var maxReconnectTime: TimeInterval = 30.0

        public var backoffResetThreshold: TimeInterval = 60.0

        public var idleTimeout: TimeInterval = 300.0

        private var session: URLSessionConfiguration = .default

        public var connectionErrorHandler: ConnectionErrorHandler = { error in
            (error as? UnsuccessfulResponseError)?.responseCode == 204 ? .shutdown : .proceed
        }

        public init(handler: any EventHandler, url: URL) {
            self.handler = handler
            self.url = url
        }
    }
}

extension EventSource.Config {
    public var urlSessionConfiguration: URLSessionConfiguration {
        get {
            let copy = Self.copy(session)
            copy.httpAdditionalHeaders = ["Accept": "text/event-stream", "Cache-Control": "no-cache"]
            copy.timeoutIntervalForRequest = idleTimeout
            #if canImport(Darwin)
                copy.tlsMinimumSupportedProtocolVersion = .TLSv12
            #endif
            return copy
        }
        set { session = Self.copy(newValue) }
    }

    private static func copy(_ session: URLSessionConfiguration) -> URLSessionConfiguration {
        guard let copy = session.copy() as? URLSessionConfiguration else {
            preconditionFailure("A copy of a session configuration is a session configuration")
        }
        return copy
    }
}
