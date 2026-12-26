// Copyright 2020 Catamorphic, Co. Licensed under the Apache License, Version 2.0: see NOTICE and LICENSE-APACHE.
// Changed by rule-forks from the original. The changes are in the history of this repository.

#if canImport(os)
    import Foundation
    import os.log

    struct Log {
        private let log: OSLog

        init(_ log: OSLog) {
            self.log = log
        }
    }

    extension Log {
        func callAsFunction(_ level: OSLogType, _ message: StaticString) {
            // SAFETY: the pointer is the default argument, this image.
            unsafe os_log(message, log: log, type: level)
        }

        func callAsFunction(_ level: OSLogType, _ message: StaticString, _ first: String) {
            // SAFETY: the pointer is the default argument, this image.
            unsafe os_log(message, log: log, type: level, first)
        }

        func callAsFunction(_ level: OSLogType, _ message: StaticString, _ first: String, _ second: String) {
            // SAFETY: the pointer is the default argument, this image.
            unsafe os_log(message, log: log, type: level, first, second)
        }
    }
#else
    struct Log {}

    extension Log {
        enum Level {
            case debug
            case info
        }

        func callAsFunction(
            _ level: Level,
            _ message: StaticString,
            _ first: @autoclosure () -> String = "",
            _ second: @autoclosure () -> String = ""
        ) {}
    }
#endif
