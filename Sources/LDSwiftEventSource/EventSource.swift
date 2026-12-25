// Copyright 2020 Catamorphic, Co. Licensed under the Apache License, Version 2.0: see NOTICE and LICENSE-APACHE.
// Changed by rule-forks from the original. The changes are in the history of this repository.

public class EventSource {
    private let delegate: EventSourceDelegate

    public init(config: Config) {
        delegate = EventSourceDelegate(config: config)
    }
}

extension EventSource {
    public func start() {
        delegate.start()
    }

    public func stop() {
        delegate.stop()
    }

    public func getLastEventId() -> String? { delegate.getLastEventId() }
}
