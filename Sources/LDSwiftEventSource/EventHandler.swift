// Copyright 2020 Catamorphic, Co. Licensed under the Apache License, Version 2.0: see NOTICE and LICENSE-APACHE.
// Changed by rule-forks from the original. The changes are in the history of this repository.

public protocol EventHandler {
    func onOpened()

    func onClosed()

    func onMessage(eventType: String, messageEvent: MessageEvent)

    func onComment(comment: String)

    func onError(error: any Swift.Error)
}
