// Copyright 2020 Catamorphic, Co. Licensed under the Apache License, Version 2.0: see NOTICE and LICENSE-APACHE.
// Changed by rule-forks from the original. The changes are in the history of this repository.

public struct MessageEvent: Equatable, Hashable {
    public let data: String

    public let lastEventId: String

    public init(data: String, lastEventId: String = "") {
        self.data = data
        self.lastEventId = lastEventId
    }
}
