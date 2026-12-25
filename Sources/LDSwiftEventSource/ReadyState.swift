// Copyright 2020 Catamorphic, Co. Licensed under the Apache License, Version 2.0: see NOTICE and LICENSE-APACHE.
// Changed by rule-forks from the original. The changes are in the history of this repository.

public enum ReadyState: String, Equatable {
    case raw

    case connecting

    case open

    case closed

    case shutdown
}
