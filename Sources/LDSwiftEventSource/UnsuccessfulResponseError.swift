// Copyright 2020 Catamorphic, Co. Licensed under the Apache License, Version 2.0: see NOTICE and LICENSE-APACHE.
// Changed by rule-forks from the original. The changes are in the history of this repository.

// SAFETY: its one property is a constant.
public class UnsuccessfulResponseError: Swift.Error, @unchecked Sendable {
    public let responseCode: Int

    public init(responseCode: Int) {
        self.responseCode = responseCode
    }
}
