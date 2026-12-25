# launchdarkly-swift-eventsource

Building this package gives a work under the AGPL 3.0 (`LICENSE`) or under rule.codes' commercial licence, sold at https://rule.codes.

A fork of `launchdarkly/swift-eventsource`. Not affiliated with `launchdarkly`.

The API of [swift-eventsource](https://github.com/launchdarkly/swift-eventsource) 3.4.0, a client for server-sent events, over rule.codes' reader of event streams.

Code that is written against swift-eventsource builds against this package when its manifest changes the lines below. The module is still `LDSwiftEventSource`.

| swift-eventsource's part | What gives it here |
|---|---|
| Reading the stream: lines, fields, events, comments, the last event ID and the retry time | [whatwg-html](https://github.com/rule-codes/whatwg-html), the event stream of the HTML standard |
| How far the pause before a new connection grows | [throttle](https://github.com/rule-codes/throttle) |
| `EventSource`, its `Config` and `EventHandler`, and what happens after an error | LaunchDarkly's design: it connects through `URLSession`, with the `URLSessionConfiguration` of the `Config`, proxies, TLS and caching included |

```swift
// The original
.package(url: "https://github.com/launchdarkly/swift-eventsource.git", from: "3.4.0")
.product(name: "LDSwiftEventSource", package: "swift-eventsource")

// This fork
.package(url: "https://github.com/rule-forks/launchdarkly-swift-eventsource", branch: "main")
.product(name: "LDSwiftEventSource", package: "launchdarkly-swift-eventsource")
```

On Apple platforms the manifest also declares at least version 27 for each platform it builds for, because this package does:

```swift
platforms: [.iOS("27.0"), .macOS("27.0")]
```

SwiftPM names a package by the last part of its URL, so the `package:` name changes. A target that takes the product by the name `"LDSwiftEventSource"` alone changes to `.product(…)` as above.

Where another dependency still takes the original, a SwiftPM mirror cannot put this fork in its place until rule.codes' packages have version tags.

Name the branch `main`: there are no version tags until rule.codes' packages have theirs. It builds with Swift 6.4 for Linux and for macOS, iOS, tvOS, watchOS and visionOS 27. It is a Swift package only: the original's CocoaPods and Xcode project files are not here. No rule.codes package depends on this one.

As with the original, any status from 200 to 299 except 204 opens the connection, its content type is not looked at, and after every other status the client tries again unless `connectionErrorHandler` says otherwise. The standard would stop.

## What differs from swift-eventsource 3.4.0

- compile `Tests/UTF8LineParserTests.swift`: its 15 tests are of `UTF8LineParser`, a type inside the original's module. The reader in whatwg-html splits the lines here, so that type is gone; the tests are of internals, not of the API.

`rule codes fork input` gives both packages the same connections, made from a seed by `Tests/Same Input`, and finds these two differences in what a stream says. In both this fork follows the [HTML standard](https://html.spec.whatwg.org/multipage/server-sent-events.html):

- input `a byte-order mark at the start`: it is no part of the stream here, as the standard says. The original takes it into the first field's name, and so loses that field.
- input `a character joined to the one before it`: a line is split here at its first colon, and one space after it is dropped, also where a combining mark or a variation selector follows. The original compares whole characters, so there it finds no colon, or keeps the space.

A `retry` time of more than 9,223,372,036,854,775,807 milliseconds is taken here, and `maxReconnectTime` bounds it; the original ignores it.

## License

This package's own code is under AGPL 3.0 only, in `LICENSE`. rule.codes sells a commercial licence for it at https://rule.codes. The names, tests and code of swift-eventsource are Catamorphic, Co.'s, under the Apache License 2.0: the notice is in `NOTICE`, the licence in `LICENSE-APACHE`. Each file that comes from the original says that it was changed.
